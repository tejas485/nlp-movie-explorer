import csv
import json
import os

def clean_json_list(json_str, key_name, limit=3):
    """Safely extracts a clean comma-separated string from TMDB JSON blocks."""
    if not json_str or json_str == "[]":
        return ""
    try:
        data = json.loads(json_str)
        return ", ".join([item[key_name] for item in data[:limit]])
    except:
        return ""

def extract_director(crew_json_str):
    """Locates and extracts the Director from the TMDB crew JSON string."""
    if not crew_json_str or crew_json_str == "[]":
        return ""
    try:
        data = json.loads(crew_json_str)
        for member in data:
            if member.get('job') == 'Director':
                return member.get('name', '')
    except:
        pass
    return ""

def merge_tmdb_datasets():
    movies_path = "assets/data/tmdb_5000_movies.csv"
    credits_path = "assets/data/tmdb_5000_credits.csv"
    output_path = "assets/data/TMDbTrendingMovies.csv"

    if not os.path.exists(movies_path) or not os.path.exists(credits_path):
        print("Error: Ensure both tmdb_5000 files are inside assets/data/")
        return

    # Step A: Load credits data indexed by movie ID into local RAM memory
    credits_map = {}
    with open(credits_path, mode='r', encoding='utf-8', errors='ignore') as f:
        reader = csv.DictReader(f)
        for row in reader:
            # Map 'movie_id' (or fallback 'id') to cast/crew details
            m_id = row.get('movie_id', row.get('id', '')).strip()
            if m_id:
                credits_map[m_id] = {
                    "cast": clean_json_list(row.get('cast', ''), 'name', limit=4), # Top 4 actors
                    "director": extract_director(row.get('crew', ''))
                }

    # Step B: Read movies and write out the combined output rows stream
    with open(movies_path, mode='r', encoding='utf-8', errors='ignore') as f_in, \
            open(output_path, mode='w', encoding='utf-8', newline='') as f_out:

        reader = csv.DictReader(f_in)
        # Define clean, explicit output headers
        fieldnames = ['title', 'overview', 'genres', 'cast', 'director', 'runtime']
        writer = csv.DictWriter(f_out, fieldnames=fieldnames)
        writer.writeheader()

        for row in reader:
            m_id = row.get('id', '').strip()
            credit_data = credits_map.get(m_id, {"cast": "", "director": ""})

            writer.writerow({
                "title": row.get('title', '').strip(),
                "overview": row.get('overview', '').strip(),
                "genres": clean_json_list(row.get('genres', ''), 'name', limit=3),
                "cast": credit_data["cast"],
                "director": credit_data["director"],
                "runtime": row.get('runtime', '100')
            })

    print(f"🎉 Merge successful! Generated complete structural file at: {output_path}")

if __name__ == "__main__":
    merge_tmdb_datasets()

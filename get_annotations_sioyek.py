import sqlite3
import sys
import json
import os

sioyek_local_db_path = os.path.expanduser("~/Library/Application Support/sioyek/local.db")
sioyek_global_db_path = os.path.expanduser("~/Library/Application Support/sioyek/shared.db")

def get_document_info(doc_path):
    result = {
        "path": doc_path,
        "hashes": [],
        "annotations": []
    }

    # Step 1: Get hashes from local.db
    try:
        with sqlite3.connect(sioyek_local_db_path) as local_conn:
            cursor = local_conn.cursor()
            cursor.execute("SELECT hash FROM document_hash WHERE path = ?", (doc_path,))
            hashes = cursor.fetchall()
            result["hashes"] = [h[0] for h in hashes]
    except Exception as e:
        result["error"] = f"Error reading local.db: {str(e)}"
        return result

    if not result["hashes"]:
        result["message"] = "No hashes found for the path."
        return result

    # Step 2: Get annotations from shared.db using all hashes
    try:
        with sqlite3.connect(sioyek_global_db_path) as global_conn:
            cursor = global_conn.cursor()
            for h in result["hashes"]:
                cursor.execute("SELECT desc FROM highlights WHERE document_path = ?", (h,))
                annotations = [row[0] for row in cursor.fetchall()]
                result["annotations"].extend(annotations)
    except Exception as e:
        result["error"] = f"Error reading shared.db: {str(e)}"

    return result

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python script.py /path/to/document.pdf")
        sys.exit(1)

    input_path = sys.argv[1]
    output = get_document_info(input_path)
    print(json.dumps(output, indent=2))

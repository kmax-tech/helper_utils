import sqlite3

# configuration of paths
local_db_path = "/Users/max/Library/Application Support/sioyek/local.db"
shared_db_path = "/Users/max/Library/Application Support/sioyek/shared.db"


def open_database(db_path):
    """
    Open a SQLite database file and return the connection.
    
    Args:
        db_path (str): Path to the SQLite database file
        
    Returns:
        sqlite3.Connection: Database connection object
    """
    try:
        conn = sqlite3.connect(db_path)
        print(f"Successfully connected to database: {db_path}")
        return conn
    except sqlite3.Error as e:
        print(f"Error connecting to database: {e}")
        return None


def print_tables_and_columns(conn):
    """
    Print all tables and their columns from the SQLite database.
    
    Args:
        conn (sqlite3.Connection): Database connection object
    """
    cursor = conn.cursor()
    
    # Get all tables
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
    tables = cursor.fetchall()
    
    print("\nDatabase Tables and Columns: ")
    print("=" * 50)
    
    for table in tables:
        table_name = table[0]
        print(f"\nTable: {table_name}")
        print("-" * 30)
        
        # Get column information for each table
        cursor.execute(f"PRAGMA table_info({table_name});")
        columns = cursor.fetchall()
        
        for col in columns:
            col_name = col[1]
            col_type = col[2]
            print(f"  - {col_name} ({col_type})")


def get_document_hash(conn, file_path):
    """
    Get the document hash for a specific file path.
    
    Args:
        conn (sqlite3.Connection): Database connection object
        file_path (str): Path to the document
    """


    if conn is None:
        print("Failed to connect to local database")
        return None

    cursor = conn.cursor()
    try:
        cursor.execute("SELECT hash FROM document WHERE path = ?", (file_path,))
        result = cursor.fetchone()
        return result[0]

    except sqlite3.Error as e:
        print(f"Error querying document hash: {e}")


def get_highlights_for_document(conn, doc_path):
    """
    Get all highlights for a document with path containing the given string.
    
    Args:
        conn (sqlite3.Connection): Database connection object
        doc_path (str): Part of the document path to search for
    """
    if conn is None:
        print("Failed to connect to database")
        return None

    cursor = conn.cursor()
    try:
 
        cursor.execute("""
            SELECT h.*
            FROM highlights h
            WHERE h.document_path = ?
        """, (doc_path,))
        
        highlights = cursor.fetchall()
        
        # Get column names
        column_names = [description[0] for description in cursor.description]
        
        print(f"\nFound {len(highlights)} highlight for document '{doc_path}':")
        print("=" * 80)
        
        for highlight in highlights:
            print("\nHighlight:")
            highlight_dict = dict(zip(column_names, highlight))
            for name, value in highlight_dict.items():
                print(f"  {name}: {value}")
        return highlight_dict

    except sqlite3.Error as e:
        print(f"Error querying highlights: {e}")
        return None
    
# sort highlights for a single document
def sort_highlights(l):
begin_y


if __name__ == "__main__":
    
    conn_local = open_database(local_db_path)
    conn_shared = open_database(shared_db_path)

    # if conn_local:
    #     print_tables_and_columns(conn_local)
    #     conn_local.close()
    if conn_shared:
        get_highlights_for_document(conn_shared,"102cbe53897716c7c154ec10c2c50d1a"),
        conn_shared.close() 


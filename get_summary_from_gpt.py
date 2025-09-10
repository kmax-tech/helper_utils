import sys
import re
import os
from openai import OpenAI
from pypdf import PdfReader
from dotenv import load_dotenv

load_dotenv()

client = OpenAI(api_key=os.getenv("GPT_KEY"))
import requests
import tempfile

# === CONFIG ===
  # Replace with your actual OpenAI API key
model = "gpt-4o-2024-08-06"  # or "gpt-3.5-turbo"
# gpt-4o-mini-2024-07-18

FILE_NAME = ""  # global to share between functions
DEFAULT_STORE_OF_FILES = "/Users/max/work/tmp"

def download_pdf(url):
    print(f"Downloading PDF from {url} ...")
    response = requests.get(url)
    response.raise_for_status()

    # Ensure the folder exists
    os.makedirs(DEFAULT_STORE_OF_FILES, exist_ok=True)

    # Create a unique temp file in your folder
    tmp_fd, tmp_path = tempfile.mkstemp(suffix=".pdf", dir=DEFAULT_STORE_OF_FILES)
    with os.fdopen(tmp_fd, 'wb') as tmp_file:
        tmp_file.write(response.content)

    print(f"Downloaded to {tmp_path}")
    return tmp_path

def extract_text_from_pdf(path):
    with open(path, 'rb') as f:
        reader = PdfReader(f)
        text = ""
        for page in reader.pages:
            page_text = page.extract_text()
            if page_text:
                text += page_text + "\n"
    return text


def get_summary(text):
    prompt = (
        f"""You are an assistant that reads scientific papers and generates concise summaries in Markdown format.

        Task:  
        Summarize the scientific paper below with:

        - Title, Year, and Author(s)  
        - Summary: 1-2 sentence high-level overview  
        - Key Points: 3-6 bullet points highlighting the main contributions, methods, and findings

        Paper Content:  
        {text}

        Output Format (Markdown):  
        **Title:** <Paper title>  
        **Year:** <Publication year>  
        **Author(s):** <Author names>  

        **Summary:**  
        *<Concise overview of the paper>*

        **Key Points:**  
        - ...
        - ...
        - ...
        - ...
        """
    )
    
    response = client.chat.completions.create(model=model,
    messages=[
        {"role": "system", "content": "You summarize scientific papers in short markdown."},
        {"role": "user", "content": prompt}
    ],
    temperature=0.3,
    max_tokens=500)
    return response.choices[0].message.content.strip()


def ask_metadata_from_gpt(text):
    prompt = (
        "You are an assistant that extracts metadata from a scientific paper.\n"
        "Given the full text of the paper, please provide ONLY the following three items separated by semicolons:\n"
        "1) First author's last name (lowercase, no spaces),\n"
        "2) Two-digit publication year,\n"
        "3) Full paper title (plain text, no special formatting).\n\n"
        f"Paper text:\n{text}\n\nMetadata:"
    )
    response = client.chat.completions.create(model=model,
    messages=[
        {"role": "system", "content": "You extract metadata from scientific papers."},
        {"role": "user", "content": prompt}
    ],
    temperature=0,
    max_tokens=100)
    metadata = response.choices[0].message.content.strip()
    return metadata


def sanitize_filename(filename):
    filename = filename.lower()
    filename = filename.replace(" ", "-")
    filename = re.sub(r"[^a-z0-9\-]", "", filename)
    filename = re.sub(r"-+", "-", filename)
    filename = filename.strip("-")
    return filename


def extract_metadata(text):
    global FILE_NAME

    metadata_str = ask_metadata_from_gpt(text)
    # Expected format: "lastname;yy;Full Paper Title"
    parts = metadata_str.split(";")
    if len(parts) == 3:
        first_author_lastname = parts[0].strip().lower()
        year = parts[1].strip()
        title_line = parts[2].strip()

    title_line = sanitize_filename(title_line or "full-paper")

    FILE_NAME = f"{first_author_lastname}{year}-{title_line}"
    filename = f"{FILE_NAME}.md"

    return filename


def rename_pdf_file(pdf_path):
    global FILE_NAME
    dir_path = os.path.dirname(pdf_path)
    new_pdf_name = f"{FILE_NAME}.pdf"
    new_pdf_path = os.path.join(dir_path, new_pdf_name)

    # Only rename if different filename (case-insensitive)
    current_pdf_name = os.path.basename(pdf_path)
    if current_pdf_name.lower() != new_pdf_name.lower():

        # if os.path.exists(target_pdf_path):
        #     # Avoid clobbering
        #     target_pdf_path = unique_path(args.outdir, filename_base, ".pdf")
        print(f"Renaming PDF from '{current_pdf_name}' to '{new_pdf_name}'")
        os.rename(pdf_path, new_pdf_path)
        return new_pdf_name
    else:
        print("PDF filename matches the target name; no rename needed.")
        return current_pdf_name


def main():

    if len(sys.argv) != 2:
        print("Usage: python script.py /path/to/paper.pdf OR URL")
        sys.exit(1)
    input_path_or_url = sys.argv[1]

    # If input looks like a URL, download it first
    if input_path_or_url.startswith("http://") or input_path_or_url.startswith("https://"):
        pdf_path = download_pdf(input_path_or_url)
    else:
        pdf_path = input_path_or_url

    if not os.path.isfile(pdf_path):
        print(f"File not found: {pdf_path}")
        sys.exit(1)

    print("Extracting text from PDF...")
    text = extract_text_from_pdf(pdf_path)

    print("Generating summary with ChatGPT...")
    summary = get_summary(text)

    filename = extract_metadata(text)

    pdf_dir = os.path.dirname(pdf_path)  # get directory of the PDF file
    summary_path = os.path.join(pdf_dir, filename)

    print(f"Saving summary to {summary_path}...")

    # Rename the original PDF file to metadata-based filename if needed
    pdf_name = rename_pdf_file(pdf_path)

    with open(summary_path, "a", encoding="utf-8") as f:
        f.write(f"**File:** {pdf_name}\n")
        f.write(summary)
        f.write("\n\n---\n# Notes:\n\n")
                
    print("Done.")


if __name__ == "__main__":
    main()

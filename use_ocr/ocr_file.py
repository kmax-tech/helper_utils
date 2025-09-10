# First, install dependencies if you haven't already:
# pip install pytesseract pdf2image pillow

from pdf2image import convert_from_path
import pytesseract

# Path to your PDF file
pdf_path = '/Users/max/prakken00-on-diaologue-systems-with-speech-acts-arguments-and-counterarguments.pdf'

# Convert PDF pages to images
pages = convert_from_path(pdf_path, dpi=300)

# OCR each page and collect text
full_text = ""
for i, page in enumerate(pages):
    text = pytesseract.image_to_string(page)
    full_text += f"--- Page {i+1} ---\n{text}\n"

print(full_text)
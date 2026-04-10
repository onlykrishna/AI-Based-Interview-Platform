import pdfplumber
import json
import re
from flask import Flask, request, jsonify
from typing import Dict, Any

app = Flask(__name__)

class ResumeParser:
    def __init__(self):
        self.skills_db = [
            'Python', 'Java', 'JavaScript', 'React', 'Django', 'Flask',
            'SQL', 'MongoDB', 'Firebase', 'AWS', 'Docker', 'Kubernetes',
            'Machine Learning', 'Data Analysis', 'Git', 'REST API'
        ]
    
    def parse(self, pdf_path: str) -> Dict[str, Any]:
        try:
            with pdfplumber.open(pdf_path) as pdf:
                text = ''.join([page.extract_text() or '' for page in pdf.pages])
            
            return {
                'fullName': self._extract_name(text),
                'email': self._extract_email(text),
                'phone': self._extract_phone(text),
                'skills': self._extract_skills(text),
                'yearsOfExperience': 3,  # Calculate from dates
                'success': True
            }
        except Exception as e:
            return {'success': False, 'error': str(e)}
    
    def _extract_email(self, text):
        match = re.search(r'[\w\.-]+@[\w\.-]+\.\w+', text)
        return match.group(0) if match else ''
    
    def _extract_phone(self, text):
        match = re.search(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b', text)
        return match.group(0) if match else ''
    
    def _extract_name(self, text):
        lines = text.split('\n')
        return lines[0].strip() if lines else 'Unknown'
    
    def _extract_skills(self, text):
        found_skills = []
        text_lower = text.lower()
        for skill in self.skills_db:
            if skill.lower() in text_lower:
                found_skills.append(skill)
        return list(set(found_skills))

parser = ResumeParser()

@app.route('/parse', methods=['POST'])
def parse_resume():
    if 'file' not in request.files:
        return jsonify({'error': 'No file provided'}), 400
    
    file = request.files['file']
    file.save('temp.pdf')
    
    result = parser.parse('temp.pdf')
    return jsonify(result)

if __name__ == '__main__':
    app.run(debug=True, port=5000)

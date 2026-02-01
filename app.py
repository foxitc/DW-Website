"""
DW Roofing & Maintenance Website
Professional roofing services across East Midlands
"""

import os
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime
from flask import Flask, render_template, request, jsonify
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

# Configuration
CONTACT_EMAIL = "info@d-w-roofing.co.uk"
SMTP_SERVER = os.getenv("SMTP_SERVER", "smtp.office365.com")
SMTP_PORT = int(os.getenv("SMTP_PORT", 587))
SMTP_USER = os.getenv("SMTP_USER", "")
SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")

@app.route("/")
def index():
    """Main landing page"""
    return render_template("index.html")

@app.route("/api/contact", methods=["POST"])
def contact():
    """Handle contact form submissions"""
    try:
        data = request.get_json()
        
        name = data.get("name", "").strip()
        email = data.get("email", "").strip()
        phone = data.get("phone", "").strip()
        service = data.get("service", "").strip()
        message = data.get("message", "").strip()
        
        # Validation
        if not name or not email or not phone or not message:
            return jsonify({"success": False, "error": "Please fill in all required fields"}), 400
        
        # Build email content
        email_body = f"""
New enquiry from DW Roofing Website

Date: {datetime.now().strftime("%d/%m/%Y %H:%M")}

Customer Details:
-----------------
Name: {name}
Email: {email}
Phone: {phone}
Service Required: {service or "Not specified"}

Message:
--------
{message}

---
This enquiry was submitted via the DW Roofing website contact form.
        """
        
        # Send email if SMTP is configured
        if SMTP_USER and SMTP_PASSWORD:
            try:
                msg = MIMEMultipart()
                msg["From"] = SMTP_USER
                msg["To"] = CONTACT_EMAIL
                msg["Subject"] = f"Website Enquiry: {service or 'General'} - {name}"
                msg["Reply-To"] = email
                
                msg.attach(MIMEText(email_body, "plain"))
                
                with smtplib.SMTP(SMTP_SERVER, SMTP_PORT) as server:
                    server.starttls()
                    server.login(SMTP_USER, SMTP_PASSWORD)
                    server.send_message(msg)
                    
                app.logger.info(f"Contact form email sent for {name} ({email})")
                
            except Exception as e:
                app.logger.error(f"Failed to send email: {e}")
                # Still return success - we'll log it even if email fails
        else:
            # Log the enquiry if email not configured
            app.logger.info(f"Contact form submission (email not configured):\n{email_body}")
        
        return jsonify({
            "success": True,
            "message": "Thank you for your enquiry. We'll be in touch within 24 hours."
        })
        
    except Exception as e:
        app.logger.error(f"Contact form error: {e}")
        return jsonify({"success": False, "error": "Something went wrong. Please try again."}), 500


@app.route("/health")
def health():
    """Health check endpoint"""
    return jsonify({"status": "healthy", "service": "dw-roofing"})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8095, debug=True)

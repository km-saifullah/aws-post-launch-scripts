#!/bin/bash
# Update all packages
sudo yum update -y
# Install Apache web server
sudo yum install httpd -y
# Start the Apache service
sudo systemctl start httpd
# Enable Apache to start automatically on boot
sudo systemctl enable httpd
# Create a simple custom web page
echo "<h1>Hello from my EC2 Web Server!</h1>" | sudo tee /var/www/html/index.html

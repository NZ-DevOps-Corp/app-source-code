# File: app-source-code/Dockerfile (NEW SECURE STANDARD)

# --- STAGE 1: BUILDER ---
FROM python:3.11-slim AS builder

# Set unbuffered output for the builder
ENV PYTHONUNBUFFERED 1

WORKDIR /app

# Install dependencies (only required tools for building/testing go here)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source code
COPY . .
# Optional: Add build steps for compiled languages here

# --- STAGE 2: FINAL MINIMAL IMAGE (Security Enforced) ---
# Use a minimal runtime for the final image
FROM python:3.11-slim

# Create a non-root user for security (UID 1000)
RUN useradd --create-home --shell /bin/bash appuser

WORKDIR /home/appuser/app

# Copy built code/dependencies from the builder stage
COPY --from=builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=builder /app .

# Switch to the non-root user (CRITICAL SECURITY STEP)
USER appuser

# Expose port (if applicable)
EXPOSE 80

# Command to run the application
CMD ["python", "app.py"]
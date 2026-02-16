# 1. Base Image
FROM python:3.11-slim

# 2. Setup Non-Root User (Required by Hugging Face)
RUN useradd -m -u 1000 user

# 3. Set Working Directory & Environment Variables
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/home/user/.local/bin:$PATH"

# 4. Install System Dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc libpq-dev && \
    rm -rf /var/lib/apt/lists/*

# 5. Install Python Dependencies
COPY --chown=user requirements.txt .
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# 6. Copy Application Code
COPY --chown=user . .

# 7. Create Necessary Directories (for media uploads)
RUN mkdir -p /app/media /app/staticfiles && \
    chown -R user:user /app/media /app/staticfiles
# Ensure the folder exists and the user owns it
RUN mkdir -p /app/media/sample_images && \
    chown -R user:user /app/media
    
# 8. Switch to Non-Root User
USER user

# 9. Collect Static Files (so admin panel looks right)
# We set a dummy secret key just for the build process
RUN SECRET_KEY=build_secret python manage.py collectstatic --noinput

# 10. Expose Hugging Face Port
EXPOSE 7860

# 11. Startup Command
# Binds to 0.0.0.0:7860 and uses your project name 'cropdoc'
CMD ["gunicorn", "--bind", "0.0.0.0:7860", "cropdoc.wsgi:application"]
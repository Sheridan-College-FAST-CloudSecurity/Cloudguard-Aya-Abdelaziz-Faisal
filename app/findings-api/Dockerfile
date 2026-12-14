# Builder Stage (pip and the build tools stay here, they are not copied to the final image)
# Python image pinned by digest (the image cannot change without us knowing)
FROM python:3.15@sha256:d7b6a37ac99f6b70421289ab39653d5afa3442dbf8da38fe9da1faed005561d8 AS builder
WORKDIR /app
#Copy the requirements file first
COPY requirements.txt .
#Install the packages in one folder, without the pip cache
RUN pip install --no-cache-dir --target=/python-packages -r requirements.txt

# Production Stage
#Use the slim image to make the image smaller, pinned by digest
FROM python:3.15-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
WORKDIR /app
#Install curl for the health check and remove the package lists
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
#Remove pip: packages are installed in the builder stage, and pip is not needed at runtime
RUN python -m pip uninstall -y pip
#Copy the packages from the builder stage
COPY --from=builder /python-packages /python-packages
#Tell python where the packages are
ENV PYTHONPATH=/python-packages
#Create a non-root user
RUN adduser --disabled-password --gecos '' appuser

#Copy the application files (.dockerignore keeps secrets, tests and cache files out)
COPY . .
#Make appuser the owner of the app folder
RUN chown -R appuser:appuser /app
#Run the container as appuser not root
USER appuser

#The port of the API
EXPOSE 8000

#Check the health endpoint to see if the container is healthy
HEALTHCHECK CMD curl -f http://localhost:8000/health || exit 1
#Run the FastAPI application
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

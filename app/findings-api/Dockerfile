# Builder Stage (pip and the build tools stay here, they are not copied to the final image)
# Python 3.13 on Debian 13, the same Python version as the distroless image below, pinned by digest
FROM python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS builder
WORKDIR /app
#Copy the requirements file first
COPY requirements.txt .
#Install the packages in one folder, without the pip cache
RUN pip install --no-cache-dir --target=/python-packages -r requirements.txt

# Production Stage
# Bonus: distroless image, pinned by digest. It has only Python and its libraries:
# no shell, no package manager, no pip and no curl, so an attacker has almost no tools
FROM gcr.io/distroless/python3-debian13:nonroot@sha256:ea9e345788506e3b546f48ac256f461ab4c98bd08360878ae27fb1ec500304f0
WORKDIR /app
#Copy the packages from the builder stage
COPY --from=builder /python-packages /python-packages
#Tell python where the packages are
ENV PYTHONPATH=/python-packages
#Copy the application files (.dockerignore keeps secrets, tests and cache files out)
#They stay owned by root, so the app user can read them but not change them
COPY . .
#Run the container as the distroless nonroot user (uid 65532), not root
USER nonroot

#The port of the API
EXPOSE 8000

#Check the health endpoint with Python (there is no curl or shell in a distroless image)
HEALTHCHECK CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health', timeout=3)"]
#Run the FastAPI application
ENTRYPOINT ["python3", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

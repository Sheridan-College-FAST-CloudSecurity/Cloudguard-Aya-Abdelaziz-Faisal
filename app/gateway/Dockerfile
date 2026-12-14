# Builder Stage (only used to prepare the configuration)
# Unprivileged nginx image (runs as a normal user on port 8080), pinned by digest (the image cannot change without us knowing)
FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e AS builder
#Copy our nginx configuration (.dockerignore allows only nginx.conf)
COPY nginx.conf /etc/nginx/nginx.conf

# Production Stage
FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
#Install the latest Alpine security fixes (the pinned base image is older than its fixes)
USER root
RUN apk upgrade --no-cache
#Copy only the configuration from the builder stage
COPY --from=builder /etc/nginx/nginx.conf /etc/nginx/nginx.conf
#Run the container as the nginx user not root
USER nginx

#The port of the gateway
EXPOSE 8080

#Check the health endpoint to see if the container is healthy
HEALTHCHECK CMD wget -q --spider http://127.0.0.1:8080/health || exit 1

# Builder Stage
# Unprivileged nginx image (runs as a normal user on port 8080), pinned by digest
FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e AS builder
#Copy our nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Production Stage
FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
#Copy only the configuration from the builder stage
COPY --from=builder /etc/nginx/nginx.conf /etc/nginx/nginx.conf
#Run the container as the nginx user not root
USER nginx

#The port of the gateway
EXPOSE 8080

#Check the health endpoint to see if the container is healthy
HEALTHCHECK CMD wget -q --spider http://localhost:8080/health || exit 1

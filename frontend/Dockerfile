###############################################################################################
# Psychmatch - Frontend - Base (development)
###############################################################################################
FROM node:26.15.0 as psychmatch-frontend-base

RUN mkdir -p /srv/app
WORKDIR /srv/app

RUN mkdir -p /docker

# update the image
RUN apt-get -o Acquire::Check-Valid-Until=false -o Acquire::Check-Date=false update
RUN apt-get upgrade -y
RUN apt-get install vim -y
RUN apt-get install net-tools -y
RUN apt-get install dos2unix -y

###############################################################################################
# Psychmatch - Frontend - DEVELOPMENT
###############################################################################################
FROM psychmatch-frontend-base as psychmatch-frontend-dev

COPY ./docker/entrypoint.sh /docker
RUN chmod +x /docker/entrypoint.sh
RUN dos2unix /docker/entrypoint.sh

EXPOSE 3100
ENTRYPOINT [ "/docker/entrypoint.sh" ]

###############################################################################################
# Psychmatch - Frontend - BUILD
###############################################################################################
FROM node:26.15.0-slim as psychmatch-frontend-build

WORKDIR /srv/app

# Install dependencies first, so this layer stays cached when only source files change
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# REACT_APP_* values are compiled into the static bundle, so they are set at image build time.
# The Azure tenant and client IDs are not secrets: every visitor's browser receives them.
ARG REACT_APP_BACKEND_URL=https://api.psychmatch.app.levell.ch
ARG REACT_APP_AZURE_ID
ARG REACT_APP_AZURE_CLIENT_ID
RUN test -n "$REACT_APP_AZURE_ID" && test -n "$REACT_APP_AZURE_CLIENT_ID" \
    || (echo "Build args REACT_APP_AZURE_ID and REACT_APP_AZURE_CLIENT_ID are required" && exit 1)
RUN npm run build

###############################################################################################
# Psychmatch - Frontend - PRODUCTION
###############################################################################################
FROM nginxinc/nginx-unprivileged:stable-alpine as psychmatch-frontend-deploy

COPY ./docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=psychmatch-frontend-build /srv/app/build /usr/share/nginx/html

EXPOSE 3100

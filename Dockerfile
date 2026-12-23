FROM eclipse-temurin:8-jdk-jammy

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update -qq && apt-get install -qq --no-install-recommends \
  ca-certificates curl wget unzip python3-pip \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

# NodeSource는 jammy용 Node 12를 배포하지 않으므로 nodejs.org 배포본을 checksum으로 확인해 설치한다.
ENV NODE_VERSION=12.22.12
ENV NODE_SHA256=ff92a45c4d03e8e270bec1ab337b8fff6e9de293dabfe7e8936a41f2fb0b202e
RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.gz" -o /tmp/node.tar.gz && \
  echo "${NODE_SHA256}  /tmp/node.tar.gz" | sha256sum -c - && \
  tar -xzf /tmp/node.tar.gz -C /usr/local --strip-components=1 && \
  rm /tmp/node.tar.gz

RUN mkdir /opt/gradle && \
  wget -q "https://downloads.gradle.org/distributions/gradle-5.6.2-bin.zip" -O "gradle-5.6.2-bin.zip" && \
  unzip -q -d /opt/gradle gradle-5.6.2-bin.zip && \
  mkdir /openapi-generator && \
  wget -q https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/4.3.1/openapi-generator-cli-4.3.1.jar \
  -O /openapi-generator/openapi-generator-cli.jar && \
  ln -s /opt/gradle/gradle-5.6.2/bin/gradle /usr/bin/gradle && \
  pip3 install wheel && \
  pip3 install --upgrade setuptools && \
  pip3 install PyYAML 

# COPY gradle /openapi-generator/gradle
COPY entrypoint.py /entrypoint.py

RUN chmod +x /entrypoint.py

ENTRYPOINT ["/entrypoint.py"]


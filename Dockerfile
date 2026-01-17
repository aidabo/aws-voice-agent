# Use AWS Lambda Node.js 20 Base Image
FROM public.ecr.aws/lambda/nodejs:20

# 1. Install Dependencies
COPY package.json ./
RUN npm install --omit=dev

# 2. Copy Source Code
COPY src/ ./src/

# 3. Default Command (Will be overridden by AWS Lambda configuration)
CMD [ "src/llm.handler" ]
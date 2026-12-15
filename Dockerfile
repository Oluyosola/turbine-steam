# Web test interface for the turbine_es expert system (strictly SWI-Prolog).
# The diagnostic engine, case files and configurations are copied unchanged.
FROM swipl:10.1.5

WORKDIR /app
COPY src ./src
COPY data/cases_handmade.pl data/cases_dev.pl data/cases_locked.pl ./data/
COPY experiments/configs.pl ./experiments/configs.pl
COPY web ./web

# Render (and most hosts) supply PORT; 10000 is Render's default.
ENV PORT=10000
EXPOSE 10000

CMD ["swipl", "web/server.pl"]

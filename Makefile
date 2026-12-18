
install:
	claude plugin validate . --strict
	claude plugin marketplace add ./ --scope project
	claude plugin install devloop@devloop --scope project
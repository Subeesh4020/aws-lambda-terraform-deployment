import unittest

from src.lambda_function import lambda_handler


class TestLambdaHandler(unittest.TestCase):

    def test_health_check(self):
        event = {
            "requestContext": {
                "http": {
                    "method": "GET"
                }
            },
            "rawPath": "/health"
        }

        response = lambda_handler(event, None)

        self.assertEqual(response["statusCode"], 200)

    def test_unknown_route(self):
        event = {
            "requestContext": {
                "http": {
                    "method": "GET"
                }
            },
            "rawPath": "/unknown"
        }

        response = lambda_handler(event, None)

        self.assertEqual(response["statusCode"], 404)


if __name__ == "__main__":
    unittest.main()
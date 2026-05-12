
import 'package:googleapis_auth/auth_io.dart';

class GetServerKey {
  Future <String> getServerKeyToken() async {
    final scopes = [
      'https://www.googleapis.com/auth/userinfo.email',
      'https://www.googleapis.com/auth/firebase.database',
      'https://www.googleapis.com/auth/firebase.messaging',
    ];

    final client= await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(
            {
              "type": "service_account",
              "project_id": "pallets-gestion",
              "private_key_id": "7de74f6a04784e2eedfee634ec03c8c37afe91f8",
              "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDGXk+tnylWvovb\nRkJfQzKT23jitxhd+utQjJqWaSQ4MKCoxs244NRFkJU3GLOiLsWZZmiEBO72PdNj\n30WviMsZYFuzKiI6mZEbp4HKrsWzILzwquvSMpIDreNMvkcjkPD2HBJg1RW8Hd2R\nYAE4QgYBETbUdp/vcnj8dIlZDtbD8fTPmbRPYNZimEsMXdE+uCYv+EM7liiQpmuu\nToEEFrSvelAprU1mlGRbfQ23OBbsfiYdOPyde3LVrTf3MNqfeSrOX8lPECQA+PGY\n9yQpiSLEbD6gPzs9dF092R9w/GLeNU6Nb8+eqGQMO5xn4QIIrYPwOku6dTAlLRbg\nBsxT6JVzAgMBAAECggEAOzDeHqUc/TTLX6k12d4fw+3bwu62dyiNudHSuOnztE6S\nSfpUXYO842sSk0esJktFjBH6QtaEBXcKUkVHsmqji9VsV2hNoWW8Xl+bw4JmHJ66\nsieWSXjsh+uFpRsr+AliVVWoCDvdCe5xdFUM2CAfUYc08K3a6GSkhFQzvZ7HZ90O\nJBTiRabAz/X1KQCXNYiYSQyu4fU62cIECQu6SBxrJKR6sz7AbASU+7fuE/dJ9qqR\ndPu+XTmiT1YclW5YkEnDrJz0letKV03OSRbGn4EreBLlRYWi+PI/wDbOCJIMl9Vm\nWsO4F77HagrYimZYixwwQ3yBpWMYdWe9Fp9CPwpMWQKBgQD6FX+v9+l4JgM2SfKl\n/2NS99CQapxEMnW+uKjmx1RZrZlDi2v8ebThEUM+EUdvLBvpeUYVKwOo/J3I9Iwa\nByK7DHt3dltk9J5eAStTFWrAItG9PC02/T91xEjMUEAQUF3ds6RSYFkSlwRNvWHt\nFBRXqG1O2AhBDfJKFXRsC3vdGwKBgQDLD5/cV4FWXBGviMNIBQiL54+ijIkC5xjV\nSr27Oof3b9JiCJ6lVQmnEEX5q+ecQG6ypejsmvpWZIaU+TgQl5L2iW3OBbbewoTa\nQl7Rl430Bc2sZU8FPqBVHK0dcYuCv/rgJCuNbkoyknbgNuej1lDhP1cnjJx4HRkw\nZUT9nnvmiQKBgQCf9aZhqMH17uJ5FB2Xnd4rEIWgCgEAAgKcRkMKsg66+bYhpQki\nSbqvhzoqdiTp8B2+Xaq9GXFS4poOEpWWhF/ropVKmTLmRS0S1c6fawCH+v2K+/Wz\nyZKQwkcKIH6JsM4JY8FES4pNwLio/OypFwHX+8xG9Rl6evAyAL0h6sqEZwKBgQC6\n698UTdjZTldZZmOc4EVFxBsMXqGg8mqBrROKTg7rTxwy8gxX1TfVeb1wXzYNN6Kv\nANqxMthOvqrEZ8WcQGsgVtGlXM1BsX3qDD6MYR5jCxSRJZDgGw4sSwFwoRzzdxXR\nTnpo7qWOeBTFwMTqpFY/grcPyPgf+Wk+i3o+nK0hQQKBgDkvB5ttPdF2HPcjaXZ+\nEh5j1rTEUgVJXD9Ej+Ohllb6DFk/MTjmVZgwYhv1zYIIn4Wz6PEZ3BHTrFPuESU4\n9t1yq3vhBWZqjpf4Z1rbGroXexUmM5TiZA5OJut2ZY8FagCGI65r0mmYkXWlv+sl\nJdqjAjU4a377MehTFgbiMC3C\n-----END PRIVATE KEY-----\n",
              "client_email": "firebase-adminsdk-7nu9c@pallets-gestion.iam.gserviceaccount.com",
              "client_id": "104251021806455258383",
              "auth_uri": "https://accounts.google.com/o/oauth2/auth",
              "token_uri": "https://oauth2.googleapis.com/token",
              "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
              "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-7nu9c%40pallets-gestion.iam.gserviceaccount.com",
              "universe_domain": "googleapis.com"

              /*
              "type": "service_account",
              "project_id": "bonillaportal",
              "private_key_id": "6374b4cbb7f242e1f9b3f99bb0bf2d9d513b27e4",
              "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDiN0vASl9P9zCd\ncthvmGz6Ys72UlKQS++VBxEokxVwWHr3Mm11a6Hr4qOogSy9y8CtA2yrywURuz80\nLtHopyogjIyVGYwdc1lQmlUgm3O3oXUHW+KkfwepHZfMAJrNVuOXrKOBFuhRVbYu\nyl3MWhmc8c6t+TSpUGmOMFf1pl4+7GltLzM4OB2V5T16yB5/mcX8w3CQ8igqGxwt\njwrm/fN753eO2LUiGPcJpkypUvn209YvlCXJM17KnUFSVSRFLh9ugN9I2cnnURAw\nMGzC2p1SYAPCnxUc5snCwb2u5SnvFsi/I8O5xw40yUiuQVOLiKH3uBuTULnYNa1Q\nWp9XuINZAgMBAAECggEAO7TPjBG1JWR/Utc4k/+9p7qDmJTy0L4SHpnuZ/CmRHA+\nCFepd0fwxVMc0gFCH1gTYzbXrGIZ1OvAi1PeOFNCtbOS+Vl0V2OWC8WoOUJ+YNW/\nDzGr2LHkgjja00/Hi/HmgSZiQ1SZ/bmrK59i8WhIgVl7LQTs5tFgAtT0qlP+ZQm+\npT/BBR32Djovqui+ZMjvLEyw+/u98Elc0CrGoMRp0dZqR3hRvtmyhC2JGTnzpXQ3\n9fHp5kra7xswpXOagiYJd5eVSA4lh7O8m/4TVj4x1vTfp3BT++5Vo+tZeCYyAVHH\n1+GnnTJMepR7S7Gr6qmOIC7o/bShFWCaYdTuLotIzwKBgQD//qIR993n9osc4dUq\n8dAU+0Bt9xL92m8cqFk395kNpPCihEwia2eAaMZXqJr3r/oVyetYflrphSY/MHso\ndQD6CwId2cTCH+cqyb/boF0YLQBJpd+sj/ktb80BTyg4be4hUcGmyqTBuKaUFv3D\nXEegGXiCUZeEQTS4l/sd495V3wKBgQDiOID5qet5f8QBwNIx4+sBp3MNPzguE81X\nNXmQ2IrnCOcZJtZn/7OcgMXzHKj9LBZMhPpI4BGD9fNy7VDZWv+AbYk8WhFFHJcR\nZYqlkY4d7CADGbTjCZUXgbOPHbp4MpFHaxyL58mDE2uD2FTzjZakaT90mm6OAuYr\n+9VdKAadxwKBgDINiYbV3g+SxxR4m4NwEG1pyuk1XANCiGMkD32/7a8bRumf0HsS\nYQRceBt/nf077TwBZQDCg+gQ3q+QPSRl7DD3ogxQHgaO0lYtaFP7APjPI7VCt384\nD1Jw/7Z30bdm1x6wq5p/GMO/5OIjtK5UBrUpBcUFSwjS7woAvVrUyQ4lAoGBANx8\nvhiY6Q2u3dfnm/dMcc1W6+hJafRfEJCjai0nIZs1LilxlSAgNWugh08A7CR2R/Wk\n1l0ZJ3k6y2GEtHxlGQqPuGa+Un7N8t/d3FirmZzIfBsJfyiaOlqC7APdsdVdVAQL\n/fLOo7XBw9TpkUMhCWaNvm9j5cU8RiMwfTEixfAZAoGBAKXLdcJ0g3ppJ9ao8PwA\nRj44Z+XQ9x/5eUd9LCqSwD49qpOBHmRuo0FY5PIRvKqBcMkBWOf9KYXn/gNEev+A\nqD67hME2RI/rTb3egcZIdlzb/OmwDnTmRZcX0TkFlaEACll9VIPqHtpRD+6tKoS0\nzx7GTGsPwAFsr7gPFTzZ6cOj\n-----END PRIVATE KEY-----\n",
              "client_email": "firebase-adminsdk-lvx83@bonillaportal.iam.gserviceaccount.com",
              "client_id": "112394750223486374163",
              "auth_uri": "https://accounts.google.com/o/oauth2/auth",
              "token_uri": "https://oauth2.googleapis.com/token",
              "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
              "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-lvx83%40bonillaportal.iam.gserviceaccount.com",
              "universe_domain": "googleapis.com"

               */
            }
        ),
        scopes,
    );
    final accessServerKey = client.credentials.accessToken.data;
    return accessServerKey;
  }
}
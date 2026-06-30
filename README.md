# CM Hospitals Project

## Application Architecture

The architecture of our application was designed and developed based on the practices suggested in class.

We followed the **Repository** pattern to manage the backend layer. We defined an abstract class `SnsDataSource` with declared functions, and implemented `SnsRepository`, which decides whether to make calls to the local database or the remote API based on connectivity status (via `ConnectivityModule`).

To maintain a clear organization, all application logic classes, such as `Hospital`, `EvaluationReport`, and `WaitingTime`, are located in the `models` folder.

Following best programming practices, all business logic and functions have been separated from the interface pages. For this purpose, we created a `widgets` folder, which contains, for example, the logic behind the `SearchBar`.

All dependencies are managed through **dependency injection** using `Provider`. This ensures that multiple instances of the same objects are not created in different parts of the application, promoting greater efficiency and maintenance of the global state.

# YouTube Demo Link

* [https://youtu.be/Pd_6ChoNjfg](https://www.google.com/search?q=https://youtu.be/Pd_6ChoNjfg)

# Class Structure

## EvaluationReport Class

### Attributes:

* `notas` – `String`
* `avaliacao` – `int`
* `data` – `DateTime`

### Methods:

* `factory EvaluationReport.fromDB(Map<String, dynamic> map)`

---

## Hospital Class

### Attributes:

* `id` – `int?`
* `name` – `String`
* `latitude` – `double?`
* `longitude` – `double?`
* `address` – `String?`
* `phoneNumber` – `int?`
* `email` – `String?`
* `district` – `String?`
* `hasEmergency` – `bool?`
* `reports` – `List<EvaluationReport>`
* `mediaAvaliacao` – `double`
* `temposEspera` – `List<WaitingTime>`

### Methods:

* `List<EvaluationReport> get`
* `factory Hospital.fromMap(Map<String, dynamic> map)`
* `factory Hospital.fromDB(Map<String, dynamic> map)`
* `Map<String, dynamic> toDb()`

---

## WaitingTime Class

### Attributes:

* `lastUpdate` – `String?`
* `description` – `String?`
* `temposDeEspera` – `List<TriagemNivel>?`

### Methods:

* `factory WaitingTime.fromMap(Map<String, dynamic> map)`
* `Map<String, dynamic> toDb()`
* `factory WaitingTime.fromDB(Map<String, dynamic> map)`

---

## SnsDataSource Class

### Methods:

* `Future<void> insertHospital(Hospital hospital)`
* `Future<List<Hospital>> getAllHospitals()`
* `Future<List<Hospital>> getHospitalsByName(String name)`
* `Future<Hospital> getHospitalDetailById(int hospitalId)`
* `Future<void> attachEvaluation(int hospitalId, EvaluationReport report)`
* `Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId)`
* `Future<void> deleteAll()`
* `Future<void> deleteAvaliation()`
* `Future<List<EvaluationReport>> getEvaluationReport(Hospital hospitalId)`
* `Future<double> media(int hospitalId)`
* `Future<bool> existeHospitais()`
* `Future<Hospital> melhorclassificado()`

---

## SnsRepository Class *(extends SnsDataSource)*

### Attributes:

* `local` – `SqfliteSnsDataSource`
* `remote` – `HttpSnsDataSource`
* `conecctivityService` – `ConnectivityModule`
* `listaHospitais` – `List<Hospital>`
* `temposEspera` – `List<WaitingTime>`
* `locationService` – `LocationModule`

---

## HttpSnsDataSource Class *(extends SnsDataSource)*

### Attributes:

* `_client` – `HttpClient`

---

## HttpClient Class

### Attributes:

* `client` – `HttpWithMiddleware`
  (built with `HttpLogger(logLevel: LogLevel.BASIC)`)

### Methods:

* `Future<Response> get({required String url, Map<String, String>? headers})`

# Screen Screenshots

## Dashboard

The application entry point features an interactive dashboard providing:

* The top-rated hospital.
* The two nearest hospitals to the user.
* The nearest hospital with an active emergency service.
* Quick access to national emergency contacts.

![img.png](img.png)

![img_1.png](img_1.png)

![img_2.png](img_2.png)
## Hospital List

Interface with all available hospitals and search support:

* SearchBar to find hospitals by name or keyword.
* Emergency filter to view only hospitals with emergency services.
* Summary information: Hospital name, district, distance to user, and emergency status.

The list allows navigation directly to the details of any hospital.


![img_3.png](img_3.png)
## Hospital Details

Each hospital has a detailed view including:

* Full address and contact info.
* Phone and email.
* Waiting times per triage level.
* User reviews and average rating.
* Emergency status.


![img_4.png](img_4.png)
![img_5.png](img_5.png)
![img_6.png](img_6.png)
## Hospital Map

The application includes an interactive map showing all available hospitals using geographic markers.

* Each hospital is represented by a map marker.
* Clicking on a marker allows access directly to the hospital's details.


![img_7.png](img_7.png)
## Hospital Evaluation

Users can rate a hospital with:

* Date and time of visit.
* Comments/opinions.
* Rating (1 to 5 stars).

Ratings affect the hospital's average and are stored locally.


![img_8.png](img_8.png)
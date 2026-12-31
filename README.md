<a id="readme-top"></a>

<!-- PROJECT HEADER -->
<div align="center">
  <h3 align="center">VetCare</h3>

  <p align="center">
    A web application to manage a group of veterinary clinics
    <br />
    <a href="#about-the-project"><strong>Explore the Documentation »</strong></a>
    <br />
    <br />
    <a href="https://github.com/belarminooO/vetcare/issues">Report Bug</a>
    ·
    <a href="https://github.com/belarminooO/vetcare/issues">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#built-with">Built With</a></li>
        <li><a href="#features--key-highlights">Features & Key Highlights</a></li>
      </ul>
    </li>
    <li>
      <a href="#architecture--constraints">Architecture & Constraints</a>
      <ul>
        <li><a href="#database-models">Database Models</a></li>
      </ul>
    </li>
    <li><a href="#lessons-learned">Lessons Learned</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation--running-locally">Installation & Running Locally</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

---

<!-- ABOUT THE PROJECT -->
## About The Project

**VetCare** is a web application to manage a group of veterinary clinics. It keeps the records of the animals and their owners, books appointments, organises the shifts of the veterinarians and stores the complete clinical history of each patient, from vaccines to surgeries.

The project was developed from scratch in **2025/26** for the *Database Systems (Sistemas de Bases de Dados)* course at **[ISEL (Instituto Superior de Engenharia de Lisboa)](https://www.isel.pt/)**, in collaboration with [@daviiip](https://github.com/daviiip). The work followed all the steps of a real database: requirements, entity-relationship model, relational model, SQL and finally the application that uses it.

It is a multi-layer Java application. Servlets receive the requests, DAO classes talk to MySQL with JDBC and JSP pages show the results. There is no ORM on purpose, because the goal was to write and understand every query, key and transaction.

It serves two kinds of users: the **reception**, which manages clients, animals and appointments, and the **management**, which assigns the schedules, reads the reports and exchanges data in XML and JSON.

<div align="center">
  <a href="preview/demo.mp4"><img src="preview/demo.webp" alt="VetCare: animals, clinical history, a new appointment and the reports" width="800"></a>
  <br>
  <a href="preview/demo.mp4">Click here to watch/download the video demo »</a>
</div>

> [!NOTE]
> The interface is in Portuguese. The project was revised after the course: the database scripts were rebuilt from the application, and several errors and security problems were corrected. All the people and animals shown are invented.

### Built With

* ![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
* ![JSP and Servlets](https://img.shields.io/badge/JSP_and_Servlets-5382A1?style=for-the-badge)
* ![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
* ![Tomcat](https://img.shields.io/badge/Tomcat-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
* ![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
* ![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css&logoColor=white)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

### Features & Key Highlights

**Clients and Animals:** people and companies, complete animal records, a species catalogue and a family tree. The age group of each animal is calculated from its species.

<div align="center">
  <img src="preview/animals.png" alt="Animal list, with search by owner" width="800">
  <br>
  <em>Animal list, with search by owner</em>
</div>

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="preview/clients.png" alt="Clients: people and companies" width="390"><br><em>Clients: people and companies</em></td>
      <td align="center"><img src="preview/animal-form.png" alt="Animal record" width="390"><br><em>Animal record</em></td>
    </tr>
  </table>
</div>

**Appointments:** booking, rescheduling, cancelling and rejecting. Weekends, Portuguese public holidays and overlapping appointments are refused.

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="preview/new-appointment.png" alt="New appointment" width="390"><br><em>New appointment</em></td>
      <td align="center"><img src="preview/appointments.png" alt="List of appointments" width="390"><br><em>List of appointments</em></td>
    </tr>
  </table>
</div>

**Clinical History:** consultations, physical exams, test results, vaccines, surgeries, deworming and treatments in a single timeline, with the next appointments at the top.

<div align="center">
  <img src="preview/clinical-history.png" alt="Clinical history of an animal" width="800">
  <br>
  <em>Clinical history of an animal</em>
</div>

**Staff Schedules:** each veterinarian is assigned to a clinic, a time slot and a type of service.

<div align="center">
  <img src="preview/schedule.png" alt="Schedules of the veterinarians" width="800">
  <br>
  <em>Schedules of the veterinarians</em>
</div>

**Management Reports:** animals above their life expectancy, owners with overweight animals, clients with more cancellations and the services of the coming week.

<div align="center">
  <img src="preview/dashboard.png" alt="Reports and data exchange" width="800">
  <br>
  <em>Reports and data exchange</em>
</div>

**Data Exchange:** the record and the clinical history of an animal can be exported and imported in XML and JSON.

**Safer Pages:** SQL values use prepared statements, and text is escaped before it is shown. Imported XML files cannot read files from the server, and appointments are only changed by POST requests.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- ARCHITECTURE & CONSTRAINTS -->
## Architecture & Constraints

```mermaid
flowchart TD
    A[Appointment request] --> W{Open day?}
    W -- no --> X[Refused]
    W -- yes --> N{Animal is free?}
    N -- no --> X
    N -- yes --> S{Service is free in the clinic?}
    S -- no --> X
    S -- yes --> I[Saved in the database]
```

| Package | Responsibility |
| --- | --- |
| `cliente`, `animal`, `veterinario` | Main records |
| `agendamento` | Appointments and calendar rules |
| `historico` | Clinical history |
| `clinica`, `manager` | Clinics, schedules and reports |
| `util` | Configuration, data exchange and helpers |

```mermaid
flowchart LR
    B[Browser] --> J[JSP pages]
    B --> S[Servlets]
    S --> D[DAO classes]
    D --> M[(MySQL)]
    S --> J
    S <--> F[XML and JSON files]
```

### Database Models

The database was designed in two steps with [ERDPlus](https://erdplus.com/). The diagrams keep the Portuguese names used in the SQL.

**Entity-relationship model:** the entities, their attributes and the relations between them. `PrestacaoServico` (a service that was provided) is the centre of the clinical history: consultations, exams, vaccines, surgeries, deworming and treatments are all special cases of it.

<div align="center">
  <img src="preview/er-model.png" alt="Entity-relationship model" width="800">
  <br>
  <em>Entity-relationship model</em>
</div>

**Relational model:** the same information as tables, with primary and foreign keys. The tables of the special cases share the key `IDPrestacao` with the base table. The key of `Escalonamento` joins the veterinarian, the service and the time slot, so the same assignment cannot be repeated.

<div align="center">
  <img src="preview/relational-model.png" alt="Relational model" width="800">
  <br>
  <em>Relational model</em>
</div>

The final script, [`create-tables.sql`](VetCare/sql/create-tables.sql), has 19 tables. During the development, the client was divided into `ClientePessoa` and `ClienteEmpresa`, and the evaluation of services (`Avaliacao`) stayed in the model as future work.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- LESSONS LEARNED -->
## Lessons Learned

* **Transactions:** a client is stored in two tables, so both inserts must succeed or fail together.
* **Specialisation in SQL:** people and companies share a base table and keep their own data in separate tables.
* **Movable holidays:** Good Friday and Corpus Christi are calculated from the date of Easter.
* **Models before code:** a mistake found in the entity-relationship model takes minutes to correct. The same mistake in the application takes hours.
* **Life without an ORM:** writing the JDBC code by hand shows what these tools do, and why connections must always be closed.
* **Rules in the right place:** keys and constraints protect the data in the database, while calendar rules are easier to test in Java.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- GETTING STARTED -->
## Getting Started

### Prerequisites

* JDK 21
* Apache Tomcat 10.1 or later
* MySQL 8
* Eclipse IDE for Enterprise Java

### Installation & Running Locally

1. Clone the repository
   ```bash
   git clone https://github.com/belarminooO/vetcare.git
   cd vetcare
   ```
2. Create the database. This deletes an existing database called `VetCare`.
   ```bash
   mysql -u root -p < VetCare/sql/create-tables.sql
   ```
3. Add the sample data (optional)
   ```bash
   mysql -u root -p < VetCare/sql/sample-data.sql
   ```
4. Create your configuration file and write your user and password in it. The file is ignored by Git.
   ```bash
   cp VetCare/src/main/webapp/WEB-INF/config.properties.example VetCare/src/main/webapp/WEB-INF/config.properties
   ```
5. In Eclipse, import the `VetCare` folder as an existing project.
6. Add the project to a Tomcat server and start it.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- USAGE -->
## Usage

Open the application address shown by Tomcat and choose a module: clients, animals, veterinarians, appointments or management.

The rules that do not need a database are tested in `src/test/java/agendamento/VetCareTest.java`, which can be run as a Java application. Sample import files are in `exemplo_importacao.xml` and `exemplo_importacao.json`.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- CONTACT -->
## Contact

Belarmino Sacate

<img src="https://skillicons.dev/icons?i=linkedin" width="20" alt="LinkedIn"/> [LinkedIn Profile](https://www.linkedin.com/in/belarmino-sacate-1b830037b/)

<img src="https://skillicons.dev/icons?i=gmail" width="20" alt="Email"/> [belarmino.s.bs@gmail.com](mailto:belarmino.s.bs@gmail.com)

Project Link: [https://github.com/belarminooO/vetcare](https://github.com/belarminooO/vetcare)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- ACKNOWLEDGMENTS -->
## Acknowledgments

* [ISEL (Instituto Superior de Engenharia de Lisboa)](https://www.isel.pt/)
* [Apache Tomcat](https://tomcat.apache.org/)
* [MySQL](https://www.mysql.com/)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

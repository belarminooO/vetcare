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
    <li><a href="#architecture--constraints">Architecture & Constraints</a></li>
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

```mermaid
flowchart LR
    B[Browser] --> J[JSP pages]
    B --> S[Servlets]
    S --> D[DAO classes]
    D --> M[(MySQL)]
    S --> J
    S <--> F[XML and JSON files]
```

This repository contains **VetCare**, an academic project developed from scratch in **2025/26** for the *Database Systems (Sistemas de Bases de Dados)* course at **[ISEL (Instituto Superior de Engenharia de Lisboa)](https://www.isel.pt/)**, in collaboration with [@daviiip](https://github.com/daviiip).

The primary goal of this project is to design a relational database and build a complete Java web application on top of it, without an ORM.

> [!NOTE]
> The interface is in Portuguese. The database creation script is not included in this repository, so the application needs an existing VetCare database.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

### Built With

![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![JSP and Servlets](https://img.shields.io/badge/JSP_and_Servlets-5382A1?style=for-the-badge)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Tomcat](https://img.shields.io/badge/Tomcat-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css&logoColor=white)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

### Features & Key Highlights

**Clients and Animals:** people and companies, animal records, species catalogue and family tree.

**Appointments:** booking, rescheduling, cancelling and rejecting. Weekends, Portuguese public holidays and overlapping appointments are refused.

**Clinical History:** consultations, exams, vaccines, surgeries, deworming and treatments in a single timeline.

**Management:** staff schedules and reports about animals, clients and the coming week.

**Data Exchange:** animal records can be exported and imported in XML and JSON.

**Safer Pages:** SQL values use prepared statements, and text is escaped before it is shown.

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

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- LESSONS LEARNED -->
## Lessons Learned

* **Transactions:** a client is stored in two tables, so both inserts must succeed or fail together.
* **Specialisation in SQL:** people and companies share a base table and keep their own data in separate tables.
* **Movable holidays:** Good Friday and Corpus Christi are calculated from the date of Easter.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- GETTING STARTED -->
## Getting Started

### Prerequisites

* JDK 21
* Apache Tomcat 10.1 or later
* MySQL 8 with the VetCare database
* Eclipse IDE for Enterprise Java

### Installation & Running Locally

1. Clone the repository
   ```bash
   git clone https://github.com/belarminooO/vetcare.git
   cd vetcare
   ```
2. In Eclipse, import the `VetCare` folder as an existing project.
3. Set the connection to your database in `src/main/webapp/WEB-INF/config.properties`.
4. Add the project to a Tomcat server and start it.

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

Belarmino Sacate - [LinkedIn Profile](https://www.linkedin.com/in/belarmino-sacate-1b830037b/) - [GitHub Profile](https://github.com/belarminooO)

Project Link: [https://github.com/belarminooO/vetcare](https://github.com/belarminooO/vetcare)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

<!-- ACKNOWLEDGMENTS -->
## Acknowledgments

* [ISEL (Instituto Superior de Engenharia de Lisboa)](https://www.isel.pt/)
* [Apache Tomcat](https://tomcat.apache.org/)
* [MySQL](https://www.mysql.com/)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

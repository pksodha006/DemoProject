// Use .apex files to store anonymous Apex.
// You can execute anonymous Apex in VS Code by selecting the
//     apex text and running the command:
//     SFDX: Execute Anonymous Apex with Currently Selected Text
// You can also execute the entire file by running the command:
//     SFDX: Execute Anonymous Apex with Editor Contents

string tempvar = 'Enter_your_name_here';
System.debug('Hello World!');
System.debug('My name is ' + tempvar);

StudentPlatformEventPublish obj = new StudentPlatformEventPublish();
obj.publishStudentEvent();

PK_BatchInsertEmployeeRecords objEmployee = new PK_BatchInsertEmployeeRecords();
Database.executeBatch(objEmployee, 5);


List<List<sObject>> searchResults = [FIND 'Oil' IN ALL FIELDS RETURNING Account(Name, Phone), Contact(LastName, Email)];
List<Account> accounts = (List<Account>)searchResults[0];
List<Contact> contacts = (List<Contact>)searchResults[1];
system.debug('acc list->'+accounts);
system.debug('Cnt list->'+contacts.size());

Map<id,account> mapAccount = new Map<id,account>([Select Id,Name from Account limit 10]);
system.debug('acc list->'+mapAccount);



string urlName = '/services/apexrest/apexclass';
HttpRequest req = new HttpRequest();

req.setEndPoint('callout:PK_JWT_Named_Cred'+urlName);
req.setMethod('GET');
//req.setHeader('Content-type', 'application/json');
//req.setHeader('Accept', 'application/json');
Http http = new Http();
HttpResponse res = http.send(req);
system.debug('resp code-> '+res.getStatusCode());
system.debug('resp-> '+res.getBody());

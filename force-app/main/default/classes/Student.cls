@RestResource(urlMapping='/apexclass/*')
global class Student {
    
    @HttpGet
	global static List<PK_Student__c> lstStudents()
    {
        return [select Name,Full_Name__c,Gender__c,Email__c,Birth_Date__c from PK_Student__c];
    }
}
import { LightningElement, track } from 'lwc';
import getDepartments from '@salesforce/apex/PK_EmployeeDetails.getDepartments';

export default class Pk_EmployeePage extends LightningElement {
    @track departments = [];
    employeee = {
        employeeName: '',
        birthDate: '',
        salary: 0,
        departmentId: ''
    };

    connectedCallback() {
        console.log('Employee Page Connected Callback called');
        this.loadDepartments();
    }

    loadDepartments() {
          getDepartments()
            .then(result => {
                console.log('Departments fetched successfully:', result);
                               
                 this.departments = Object.entries(result).map(([key, value]) => ({
                    label: value,
                    value: key
                }));
                
            })
            .catch(error => {
                console.error('Error fetching departments:', error);
            });
    }

    handleChangeEvent(event) {
        const field = event.target.name;
        const value = event.target.value;

        if (field === 'EmployeeName') {
            this.employeee.employeeName = value;
        }
        else if (field === 'BirthDate') {
            this.employeee.birthDate = value;
        }
        else if (field === 'Salary') {
            this.employeee.salary = value;
        }
        else if (field === 'DepartmentId') {
            value = event.detail.value;
            this.employeee.departmentId = value;
        }        
    }

}
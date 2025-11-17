import { LightningElement,api,wire } from 'lwc';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getBarcodeScanner } from 'lightning/mobileCapabilities';


export default class BarcodeScanner extends LightningElement {
		myScanner;
		sessionScanner;
		scanButtonDisabled = false;
		scannedBarcodes;
		@api scannedBarcode = '';
		@api label;
		@api autoNavigate;
		@api buttonLabel = 'Scan';
		@api buttonIcon = 'utility:scan';
		@api scannerInstructions;
		@api availableActions = [];
		@api allscannedBarcodes = [];
		// When component is initialized, detect whether to enable Scan button and if it is single or continuous scan
		connectedCallback() {
				this.myScanner = getBarcodeScanner();
				if (this.myScanner == null || !this.myScanner.isAvailable()) {
						this.scanButtonDisabled = true;
						//alert(this.myScanner.isAvailable());
						//alert(this.myScanner.endCapture());
						//console.log("its Desktop");
				}
		}

		beginScanning() {
				// Reset scannedBarcodes before starting new scanning session
				this.scannedBarcodes = [];

				// Make sure BarcodeScanner is available before trying to use it
				if (this.sessionScanner != null && this.sessionScanner.isAvailable()) {
						const scanningOptions = {
								barcodeTypes: [],
								instructionText: 'Scan barcodes — Click ✖︎ when done',
								successText: 'Successful scan.'
						};
						this.sessionScanner.beginCapture(scanningOptions)
								.then((scannedBarcode) => {
								this.processScannedBarcode(scannedBarcode);
								this.continueScanning();
						})
								.catch((error) => {
								this.processError(error);
								this.sessionScanner.endCapture();
						})
				}
				else {
						console.log("BarcodeScanner unavailable. Non-mobile device?");
				}
		}
		async continueScanning() {
				// Pretend to do some work; see timing note below.
				await new Promise((resolve) => setTimeout(resolve, 1000));

				this.sessionScanner.resumeCapture()
						.then((scannedBarcode) => {
						this.processScannedBarcode(scannedBarcode);
						this.continueScanning();
				})
						.catch((error) => {
						this.processError(error);
						this.sessionScanner.endCapture();
				})
		}

		processScannedBarcode(barcode) {
				// Do something with the barcode scan value:
				// - look up a record
				// - create or update a record
				// - parse data and put values into a form
				// - and so on; this is YOUR code
				console.log(JSON.stringify(barcode));
				this.scannedBarcodes.push(barcode);
				this.allscannedBarcodes.push(decodeURIComponent(barcode.value))
		}

		processError(error) {
				// Check to see if user ended scanning
				if (error.code == 'userDismissedScanner') {
						console.log('User terminated scanning session via Cancel.');
				}
				else {
						console.error(error);
				}
		}

		get scannedBarcodesAsString() {
				return this.scannedBarcodes.map(barcodeResult => {
						return barcodeResult.value;
				}).join('\n\n');
		}

		handleBeginScanClick(event) {
				// Reset scannedBarcode to empty string before starting new scan
				this.scannedBarcode = '';

				// Make sure BarcodeScanner is available before trying to use it
				// Note: We _also_ disable the Scan button if there's no BarcodeScanner
				if (this.myScanner != null && this.myScanner.isAvailable()) {
						const scanningOptions = {
								barcodeTypes: []
						};
						this.myScanner
								.beginCapture(scanningOptions)
								.then((result) => {
								console.log(result);
								
								this.scannedBarcode = decodeURIComponent(result.value);

								/*this.dispatchEvent(
										new ShowToastEvent({
												title: 'Successful Scan',
												message: 'Barcode scanned successfully.',
												variant: 'success'
										})
								);
								if(this.autoNavigate === true && this.availableActions.find(action => action ==='NEXT')){
										// navigate to the next screen
										const navigateNextEvent = new FlowNavigationNextEvent();
										this.dispatchEvent(navigateNextEvent);
								};
								 */
								
								
								this.myScanner.endCapture();
								this.dispatchEvent(new CustomEvent('barcodescanned', { detail: { barcode: this.scannedBarcode } }));
						})

								.catch((error) => {
								console.error(error);

								// Handle unexpected errors here
								// Inform the user we ran into something unexpected
								/*this.dispatchEvent(
										new ShowToastEvent({
												title: 'Barcode Scanner Error',
												message:
												'There was a problem scanning the barcode: ' +
												JSON.stringify(error) +
												' Please try again.',
												variant: 'error',
												mode: 'sticky'
										})
								);*/
						})
								.finally(() => {
								console.log('#finally');
								//alert('Herere');
								// Clean up by ending capture,
								// whether we completed successfully or had an error
								this.myScanner.endCapture();
								
						});


				} 
				else {
						// BarcodeScanner is not available
						this.dispatchEvent(
								new ShowToastEvent({
										title: 'Barcode Scanner Is Not Available',
										message: 'Try again from a supported app on a mobile device.',
										variant: 'error'})
						);
				}       
		}      
}
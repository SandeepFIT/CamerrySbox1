// Add these helper functions to your component's helper file (ComponentNameHelper.js)
({
    highlightErrorField: function(component, rowIndex, itemIndex) {
        // Use setTimeout to ensure DOM is updated
        setTimeout(function() {
            try {
                // Find the specific input using data attributes
                let selector = '[data-row="' + rowIndex + '"][data-item="' + itemIndex + '"] lightning-input';
                let inputWrapper = component.getElement().querySelector(selector);
                
                if (inputWrapper) {
                    // Add error class to the lightning-input wrapper
                    inputWrapper.classList.add('error-highlight');
                    
                    // Also add to the actual input element inside
                    let actualInput = inputWrapper.querySelector('input');
                    if (actualInput) {
                        actualInput.classList.add('error-highlight');
                        actualInput.focus(); // Focus on the error field
                    }
                } else {
                    // Fallback method: find by aura:id
                    let inputs = component.find('dispatchQty');
                    if (!Array.isArray(inputs)) inputs = [inputs];
                    
                    for (let input of inputs) {
                        let element = input.getElement();
                        if (element) {
                            let wrapper = element.closest('[data-row][data-item]');
                            if (wrapper) {
                                let dataRow = parseInt(wrapper.getAttribute('data-row'), 10);
                                let dataItem = parseInt(wrapper.getAttribute('data-item'), 10);
                                
                                if (dataRow === rowIndex && dataItem === itemIndex) {
                                    element.classList.add('error-highlight');
                                    let actualInput = element.querySelector('input');
                                    if (actualInput) {
                                        actualInput.classList.add('error-highlight');
                                        actualInput.focus();
                                    }
                                    break;
                                }
                            }
                        }
                    }
                }
            } catch (e) {
                console.error('Error highlighting field:', e);
            }
        }, 100);
    },

    clearAllHighlights: function(component) {
        setTimeout(function() {
            try {
                // Clear individual input highlights
                let allHighlighted = component.getElement().querySelectorAll('.error-highlight');
                for (let element of allHighlighted) {
                    element.classList.remove('error-highlight');
                }
                
                // Clear row highlights
                let allRowHighlights = component.getElement().querySelectorAll('.error-highlight-row');
                for (let element of allRowHighlights) {
                    element.classList.remove('error-highlight-row');
                }
            } catch (e) {
                console.error('Error clearing highlights:', e);
            }
        }, 50);
    }
})
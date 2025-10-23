let selectedLocation = null;
let teleportLocations = [];

const defaultLocations = [
   
];

function initTeleportSystem() {
    teleportLocations = defaultLocations;
    renderLocationList();
    setupEventListeners();

    if (teleportLocations.length > 0) {
        selectLocation(0);
    }
}

function renderLocationList() {
    const locationList = document.getElementById('locationList');
    locationList.innerHTML = '';
    
    teleportLocations.forEach((location, index) => {
        const locationItem = document.createElement('div');
        locationItem.className = 'location-item';
        locationItem.dataset.index = index;
        
            locationItem.innerHTML = `
                <div class="location-icon">
                    <img src="./images/IconClass_Scout.webp" alt="Location Icon" class="location-icon-img">
                </div>
                <div class="location-info">
                    <div class="location-name">${location.name}</div>
                    <div class="location-description">${location.description}</div>
                </div>
                <div class="location-price">$${location.price}</div>
            `;
        
        locationItem.addEventListener('click', () => selectLocation(index));
        locationList.appendChild(locationItem);
    });
}

function selectLocation(index) {
    document.querySelectorAll('.location-item').forEach(item => {
        item.classList.remove('selected');
    });
    
    const selectedItem = document.querySelector(`[data-index="${index}"]`);
    selectedItem.classList.add('selected');
    
    selectedLocation = teleportLocations[index];
    updateSelectedLocationInfo();
    showSelectedLocation();

    fetch(`https://${GetParentResourceName()}/teleportSystem:sfx`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    });
}

function updateSelectedLocationInfo() {
    if (!selectedLocation) return;
    
    document.getElementById('selectedLocationName').textContent = selectedLocation.name;
    document.getElementById('selectedLocationDesc').textContent = selectedLocation.description;
    document.getElementById('selectedLocationPrice').textContent = `$${selectedLocation.price}`;
    
    const teleportBtn = document.getElementById('teleportBtn');
    teleportBtn.disabled = false;
    teleportBtn.textContent = 'เดินทาง';
}

function showSelectedLocation() {
    const selectedLocationDiv = document.getElementById('selectedLocation');
    selectedLocationDiv.style.display = 'flex';
}

function hideSelectedLocation() {
    selectedLocation = null;
}

function setupEventListeners() {
    const teleportBtn = document.getElementById('teleportBtn');
    teleportBtn.addEventListener('click', handleTeleport);
    
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            closeTeleportMenu();
        }
    });
}

function handleTeleport() {
    if (!selectedLocation) return;
    
    const teleportBtn = document.getElementById('teleportBtn');
    teleportBtn.disabled = true;
    teleportBtn.textContent = 'กำลังเดินทาง...';
    
    try {
        fetch(`https://${GetParentResourceName()}/teleportSystem:teleport`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                location: selectedLocation
            })
        }).then(resp => {
            if (resp.ok) {
                return resp.json();
            } else {
                throw new Error('Network response was not ok');
            }
        }).then(resp => {
            console.log('Teleport response:', resp);
        }).catch(error => {
            console.error('Teleport error:', error);
            teleportBtn.disabled = false;
            teleportBtn.textContent = 'เดินทาง';
        });
    } catch (error) {
        console.error('Teleport error:', error);
        teleportBtn.disabled = false;
        teleportBtn.textContent = 'เดินทาง';
    }
}

function closeTeleportMenu() {
    const container = document.querySelector('.teleport-container');
    container.classList.add('closing');
    
    try {
        fetch(`https://${GetParentResourceName()}/teleportSystem:closeMenu`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({})
        }).then(resp => {
            if (resp.ok) {
                return resp.json();
            } else {
                throw new Error('Network response was not ok');
            }
        }).then(resp => {
            document.querySelector('.bg').style.display = 'none';
            container.classList.remove('closing');
            hideSelectedLocation();
        }).catch(error => {
            console.error('Close menu error:', error);
            document.querySelector('.bg').style.display = 'none';
            container.classList.remove('closing');
            hideSelectedLocation();
        });
    } catch (error) {
        console.error('Close menu error:', error);
        document.querySelector('.bg').style.display = 'none';
        container.classList.remove('closing');
        hideSelectedLocation();
    }
}

function openTeleportMenu() {
    const bg = document.querySelector('.bg');
    bg.style.display = 'block';
    
    selectedLocation = null;
    document.querySelectorAll('.location-item').forEach(item => {
        item.classList.remove('selected');
    });
    
    if (teleportLocations.length > 0) {
        selectLocation(0);
    }
}

function updateTeleportLocations(locations) {
    teleportLocations = locations;
    renderLocationList();
    
    if (teleportLocations.length > 0) {
        selectLocation(0);
    }
}

window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.type === 'openTeleportMenu') {
        openTeleportMenu();
        updateTeleportLocations(data.locations);
    } else if (data.type === 'closeTeleportMenu') {
        closeTeleportMenu();
    }
});


document.addEventListener('DOMContentLoaded', () => {
    initTeleportSystem();
});

function GetParentResourceName() {
    return window.location.hostname;
}

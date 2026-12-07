___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Firestore MCID Reader",
  "description": "Returns a JSON string mapping idvariant (item_id-item_variant) to merchantProductId from Firestore. Use the output as the Merchant Product ID Map value in the Data Manager API Conversions tag.",
  "containerContexts": [
    "SERVER"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "gcpProjectId",
    "displayName": "GCP Project ID",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "collectionId",
    "displayName": "Firestore collection ID",
    "simpleValueType": true,
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ],
    "valueHint": "Collection containing item documents keyed by idvariant"
  },
  {
    "type": "TEXT",
    "name": "itemIdField",
    "displayName": "Item ID Field Name",
    "simpleValueType": true,
    "defaultValue": "item_id",
    "valueHint": "Field in ecommerce.items that contains the item ID"
  },
  {
    "type": "TEXT",
    "name": "itemVariantField",
    "displayName": "Item Variant Field Name",
    "simpleValueType": true,
    "defaultValue": "item_variant",
    "valueHint": "Field in ecommerce.items that contains the item variant"
  },
  {
    "type": "TEXT",
    "name": "mcidFieldName",
    "displayName": "MCID Field Name",
    "simpleValueType": true,
    "defaultValue": "mcid",
    "valueHint": "Field name in Firestore document containing the merchant center item ID"
  }
]


___SANDBOXED_JS_FOR_SERVER___

const log = require('logToConsole');
const Firestore = require('Firestore');
const getType = require('getType');
const getEventData = require('getEventData');
const Promise = require('Promise');
const JSON = require('JSON');

const collectionId = data.collectionId;
const projectId = data.gcpProjectId;
const itemIdField = data.itemIdField || 'item_id';
const itemVariantField = data.itemVariantField || 'item_variant';
const mcidFieldName = data.mcidFieldName || 'mcid';

// --------------------
// Entry point
// --------------------
var eventData = getEventData('ecommerce') || {};
var items = eventData.items;

if (!items || !items.length) {
  log('No items found in ecommerce data');
  return null;
}

var results = [];
var chain = null;

for (var i = 0; i < items.length; i++) {
  var item = items[i];
  var itemId = item[itemIdField];
  var itemVariant = item[itemVariantField];

  if (!itemId || !itemVariant) {
    log('Skipping item ' + i + ': missing ' + itemIdField + ' or ' + itemVariantField);
  } else {
    var idvariant = itemId + '-' + itemVariant;

    (function(currentIdvariant) {
      if (!chain) {
        chain = getFromFirestore(collectionId, currentIdvariant)
          .then(function(mcid) {
            if (mcid) {
              results.push({ idvariant: currentIdvariant, mcid: mcid });
              log('Mapped ' + currentIdvariant + ' -> ' + mcid);
            }
          });
      } else {
        chain = chain.then(function() {
          return getFromFirestore(collectionId, currentIdvariant)
            .then(function(mcid) {
              if (mcid) {
                results.push({ idvariant: currentIdvariant, mcid: mcid });
                log('Mapped ' + currentIdvariant + ' -> ' + mcid);
              }
            });
        });
      }
    })(idvariant);
  }
}

if (chain) {
  return chain.then(function() {
    return results.length ? JSON.stringify(results) : null;
  });
}

return null;

// --------------------
// Firestore access
// --------------------
function getFromFirestore(collectionId, idvariant) {
  if (!idvariant) {
    log('No idvariant provided');
    return Promise.resolve(null);
  }

  var firestore = Firestore;
  if (getType(Firestore) === 'function') {
    firestore = Firestore();
  }

  log('Looking up MCID for idvariant: ' + idvariant);

  return firestore
    .query(
      collectionId,
      [
        ['idvariant', '==', idvariant]
      ],
      {
        projectId: projectId,
        limit: 1
      }
    )
    .then(function(result) {
      if (!result || !result.length) {
        log('No Firestore document found for idvariant: ' + idvariant);
        return null;
      }

      var mcid = result[0].data[mcidFieldName];

      if (mcid) {
        log('Found MCID for idvariant ' + idvariant + ': ' + mcid);
        return mcid;
      }

      log('No ' + mcidFieldName + ' field found in Firestore document for idvariant: ' + idvariant);
      return null;
    })
    .catch(function(err) {
      log('Firestore query error for idvariant ' + idvariant + ': ' + JSON.stringify(err));
      return null;
    });
}


___SERVER_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": {
            "type": 1,
            "string": "debug"
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_firestore",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedOptions",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "projectId"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "operation"
                  },
                  {
                    "type": 1,
                    "string": "databaseId"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "(default)"
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "read_event_data",
        "versionId": "1"
      },
      "param": [
        {
          "key": "eventDataAccess",
          "value": {
            "type": 1,
            "string": "any"
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  }
]


___TESTS___

scenarios: []


___NOTES___

Created 05/26/2026

Variable template that returns a JSON string mapping idvariant keys to merchant product IDs from Firestore.

How it works:
1. Accesses ecommerce.items from the event data
2. For each item, extracts item_id and item_variant and builds idvariant (item_id-item_variant)
3. Queries Firestore for a document where the idvariant field matches
4. Collects {idvariant, mcid} entries for each match
5. Returns a JSON string of the collected entries, or null if none found

Usage:
  Set this variable as the value of "Merchant Product ID Map (JSON)" in the
  Data Manager API Conversions tag (Items Data Override section).

  Example output:
  [{"idvariant":"123-red","mcid":"MERCH-1"},{"idvariant":"456-blue","mcid":"MERCH-2"}]

Configuration fields:
- Item ID Field Name: field containing item_id (default: 'item_id')
- Item Variant Field Name: field containing item_variant (default: 'item_variant')
- MCID Field Name: field in Firestore document with the merchant ID (default: 'mcid')

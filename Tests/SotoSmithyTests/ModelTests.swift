//===----------------------------------------------------------------------===//
//
// This source file is part of the Soto for AWS open source project
//
// Copyright (c) 2020 the Soto project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Soto project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import XCTest

@testable import SotoSmithy

class ModelTests: XCTestCase {
    func testVersion() throws {
        let json = #"{"smithy": "1.0"}"#
        let model = try Smithy().decodeAST(from: Data(json.utf8))
        XCTAssertEqual(model.version, "1.0")
    }

    func testShapesType() throws {
        let json = """
            {
                "smithy": "1.0",
                "shapes": {
                    "smithy.example#Blob": {
                        "type": "blob"
                    }
                }
            }
            """
        let model = try Smithy().decodeAST(from: Data(json.utf8))
        try model.validate()
        XCTAssertEqual(model.version, "1.0")
        XCTAssertNotNil(model.shapes[ShapeId(rawValue: "smithy.example#Blob")])
    }

    func testTraits() throws {
        let json = """
            {
                "smithy": "1.0",
                "shapes": {
                    "smithy.example#Blob": {
                        "type": "blob",
                        "traits": {
                            "smithy.api#internal": {}
                        }
                    }
                }
            }
            """
        let model = try Smithy().decodeAST(from: Data(json.utf8))
        try model.validate()
        XCTAssertEqual(model.version, "1.0")
        XCTAssertNotNil(model.shapes[ShapeId(rawValue: "smithy.example#Blob")])
        XCTAssertNotNil(model.shapes[ShapeId(rawValue: "smithy.example#Blob")]?.traits?.trait(type: InternalTrait.self))
    }

    func testSamplePaginatedTraits() throws {
        let json = """
            {
                "smithy": "1.0",
                "shapes": {
                    "smithy.example#GetFoos": {
                        "type": "operation",
                        "input": {
                            "target": "smithy.example#GetFoosInput"
                        },
                        "output": {
                            "target": "smithy.example#GetFoosOutput"
                        },
                        "traits": {
                            "smithy.api#readonly": {},
                            "smithy.api#paginated": {
                                "inputToken": "nextToken",
                                "outputToken": "nextToken",
                                "pageSize": "maxResults",
                                "items": "foos"
                            }
                        }
                    },
                    "smithy.example#GetFoosInput": {
                        "type": "structure",
                        "members": {
                            "maxResults": {
                                "target": "smithy.api#Integer"
                            },
                            "nextToken": {
                                "target": "smithy.api#String"
                            }
                        }
                    },
                    "smithy.example#GetFoosOutput": {
                        "type": "structure",
                        "members": {
                            "nextToken": {
                                "target": "smithy.api#String"
                            },
                            "foos": {
                                "target": "smithy.example#StringList",
                                "traits": {
                                    "smithy.api#required": {}
                                }
                            }
                        }
                    },
                    "smithy.example#StringList": {
                        "type": "list",
                        "member": {
                            "target": "smithy.api#String"
                        }
                    }
                }
            }
            """
        let model = try Smithy().decodeAST(from: Data(json.utf8))
        try model.validate()
    }

    func testApplyShape() throws {
        let json = """
            {
                "smithy": "1.0",
                "shapes": {
                    "smithy.example#Struct": {
                        "type": "structure",
                        "members": {
                            "foo": {
                                "target": "smithy.api#String"
                            }
                        }
                    },
                    "smithy.example#Struct$foo": {
                        "type": "apply",
                        "traits": {
                            "smithy.api#documentation": "My documentation string"
                        }
                    }
                }
            }
            """
        let model = try Smithy().decodeAST(from: Data(json.utf8))
        try model.validate()
        let structure = model.shape(for: ShapeId(rawValue: "smithy.example#Struct")) as? StructureShape
        XCTAssertEqual(
            structure?.members?["foo"]?.trait(type: DocumentationTrait.self)?.value,
            "My documentation string"
        )
    }
}

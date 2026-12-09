//===----------------------------------------------------------------------===//
//
// This source file is part of the Soto for AWS open source project
//
// Copyright (c) 2017-2026 the Soto project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of Soto project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

// Declarative endpoint traits

import SotoSmithy

/// A meta-trait that marks a trait as an endpoint modifier. Traits that are
/// marked with this trait are applied to service shapes or operation shapes
/// to indicate how a client can resolve endpoints for that service or operation.
public struct AwsEndpointModifierTrait: StaticTrait {
    public static let staticName: ShapeId = "aws.endpoints#endpointsModifier"
    public var selector: Selector { TypeSelector<StructureShape>() }
}

/// An endpoints modifier trait that indicates that a service's endpoints should be
/// resolved using the standard AWS regional patterns:
///
/// - Default: `https://{service}.{region}.{dnsSuffix}`
/// - Fips: `https://{service}-fips.{region}.{dnsSuffix}`
/// - Dualstack: `https://{service}.{region}.{dualStackDnsSuffix}`
/// - Fips/Dualstack: `https://{service}-fips.{region}.{dualStackDnsSuffix}`
public struct AwsStandardRegionalEndpointsTrait: StaticTrait {
    public static let staticName: ShapeId = "aws.endpoints#standardRegionalEndpoints"
    public var selector: Selector { TypeSelector<ServiceShape>() }
    public struct PartitionSpecialCase: Decodable {
        public let endpoint: String
        public let dualStack: Bool?
        public let fips: Bool?

        public init(endpoint: String, dualStack: Bool? = nil, fips: Bool? = nil) {
            self.endpoint = endpoint
            self.dualStack = dualStack
            self.fips = fips
        }
    }
    public struct RegionSpecialCase: Decodable {
        public let endpoint: String
        public let dualStack: Bool?
        public let fips: Bool?
        public let signingRegion: String?

        public init(endpoint: String, dualStack: Bool? = nil, fips: Bool? = nil, signingRegion: String? = nil) {
            self.endpoint = endpoint
            self.dualStack = dualStack
            self.fips = fips
            self.signingRegion = signingRegion
        }
    }
    public let partitionSpecialCases: [String: [PartitionSpecialCase]]?
    public let regionSpecialCases: [String: [RegionSpecialCase]]?

    public init(partitionSpecialCases: [String: [PartitionSpecialCase]]? = nil, regionSpecialCases: [String: [RegionSpecialCase]]? = nil) {
        self.partitionSpecialCases = partitionSpecialCases
        self.regionSpecialCases = regionSpecialCases
    }
}

/// An endpoints modifier trait that indicates that a service is partitional and a single
/// endpoint should be resolved per partition.
public struct AwsStandardPartitionalEndpointsTrait: StaticTrait {
    public static let staticName: ShapeId = "aws.endpoints#standardPartitionalEndpoints"
    public var selector: Selector { TypeSelector<ServiceShape>() }
    public struct PartitionEndpointSpecialCase: Decodable {
        public let endpoint: String?
        public let region: String?
        public let dualStack: Bool?
        public let fips: Bool?

        public init(endpoint: String? = nil, region: String? = nil, dualStack: Bool? = nil, fips: Bool? = nil) {
            self.endpoint = endpoint
            self.region = region
            self.dualStack = dualStack
            self.fips = fips
        }
    }
    public let endpointPatternType: String
    public let partitionEndpointSpecialCases: [String: [PartitionEndpointSpecialCase]]?

    public init(endpointPatternType: String, partitionEndpointSpecialCases: [String: [PartitionEndpointSpecialCase]]? = nil) {
        self.endpointPatternType = endpointPatternType
        self.partitionEndpointSpecialCases = partitionEndpointSpecialCases
    }
}

/// An endpoints modifier trait that indicates that a service has only dual stack endpoints,
/// does not support IPV4 only endpoints, and should not have the useDualStackEndpoint
/// endpoint parameter. Dual stack endpoints support IPV4 and IPV6.
public struct AwsEndpointDualStackOnlyTrait: StaticTrait {
    public static let staticName: ShapeId = "aws.endpoints#dualStackOnlyEndpoints"
    public var selector: Selector { TypeSelector<ServiceShape>() }
}

/// An endpoints modifier trait that indicates that a service has hand written endpoint rules.
public struct AwsEndpointRulesBasedEndpointsTrait: StaticTrait {
    public static let staticName: ShapeId = "aws.endpoints#rulesBasedEndpoints"
    public var selector: Selector { TypeSelector<ServiceShape>() }
}

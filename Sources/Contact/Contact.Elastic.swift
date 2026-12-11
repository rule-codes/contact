extension Contact {
    public struct Elastic: Hashable, Sendable {
        public var young: Modulus.Young.Value<Double>
        public var poisson: Strain.Ratio.Value<Double>

        public init(young: Modulus.Young.Value<Double>, poisson: Strain.Ratio.Value<Double>) {
            self.young = young
            self.poisson = poisson
        }
    }
}

extension Contact.Elastic {
    public func contact(with other: Self) -> Modulus.Young.Value<Double> {
        let a = (1 - poisson.underlying * poisson.underlying) / young.underlying
        let b = (1 - other.poisson.underlying * other.poisson.underlying) / other.young.underlying
        return Modulus.Young.pascals(1 / (a + b))
    }
}

extension Contact {
    public static func hertz(radius: Space::Space.Length<Space.Physical, Double>, between first: Elastic, and second: Elastic) -> Self {
        let depth = 0x1p-10
        let modulus = first.contact(with: second).underlying
        let push = 4.0 / 3.0 * modulus * radius.underlying.squareRoot() * depth * depth.squareRoot()
        return Self(pushing: Force.newtons(push), at: Space.Physical.metres(depth), exponent: 1.5)
    }
}

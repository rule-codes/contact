#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Contact
    import Numeric
    import Testing

    extension Allocations {
        static let steel = Contact.Elastic(young: Modulus.Young.pascals(210e9), poisson: Strain.Ratio.amount(0.3))
        static let glass = Contact.Elastic(young: Modulus.Young.pascals(72e9), poisson: Strain.Ratio.amount(0.22))
        static let contact = Contact(pushing: Force.newtons(12.5), at: Space.Physical.metres(0.001), exponent: 1.5)

        @Test
        func `Contact.Elastic.init(young:poisson:)`() {
            Self.record("Contact.Elastic.init(young:poisson:)", expected: 0) {
                Benchmark.consume(Contact.Elastic(young: Modulus.Young.pascals(210e9), poisson: Strain.Ratio.amount(0.3)))
            }
        }

        @Test
        func `Contact.Elastic.contact(with:)`() {
            Self.record("Contact.Elastic.contact(with:)", expected: 0) { Benchmark.consume(Self.steel.contact(with: Self.glass)) }
        }

        @Test
        func `Contact.init(pushing:at:exponent:)`() {
            Self.record("Contact.init(pushing:at:exponent:)", expected: 0) {
                Benchmark.consume(Contact(pushing: Force.newtons(12.5), at: Space.Physical.metres(0.001), exponent: 1.5))
            }
        }

        @Test
        func `Contact.hertz(radius:between:and:)`() {
            Self.record("Contact.hertz(radius:between:and:)", expected: 0) {
                Benchmark.consume(Contact.hertz(radius: Space.Physical.metres(0.01), between: Self.steel, and: Self.glass))
            }
        }

        @Test
        func `Contact.force(pressed:)`() {
            Self.record("Contact.force(pressed:)", expected: 0) {
                Benchmark.consume(Self.contact.force(pressed: Space.Physical.metres(0.0002)))
            }
        }

        @Test
        func `Contact.energy(pressed:)`() {
            Self.record("Contact.energy(pressed:)", expected: 0) {
                Benchmark.consume(Self.contact.energy(pressed: Space.Physical.metres(0.0002)))
            }
        }

        @Test
        func `Contact.settle(from:toward:mass:every:energy:slope:)`() {
            let contact = Self.contact
            Self.record("Contact.settle(from:toward:mass:every:energy:slope:)", expected: 0) {
                Benchmark.consume(
                    Contact.settle(
                        from: Space.Physical.metres(0),
                        toward: Space.Physical.metres(0.0005),
                        mass: Mass.kilograms(0.03),
                        every: Time.Duration.seconds(1e-6),
                        energy: { contact.energy(pressed: $0) },
                        slope: { contact.force(pressed: $0) }
                    )
                )
            }
        }
    }
#endif

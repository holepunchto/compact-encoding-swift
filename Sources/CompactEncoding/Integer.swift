extension Primitive {
  public struct UInt8: Codec {
    public typealias Value = Swift.UInt8

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 1
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      guard state.start < state.end else {
        throw EncodingError.outOfBounds
      }

      state.buffer[state.start] = value

      state.start += 1
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start < state.end else {
        throw DecodingError.outOfBounds
      }

      let value = state.buffer[state.start]

      state.start += 1

      return value
    }
  }

  public struct UInt16: Codec {
    public typealias Value = Swift.UInt16

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 2
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      guard state.start + 1 < state.end else {
        throw EncodingError.outOfBounds
      }

      state.buffer[state.start] = Swift.UInt8(value & 0xff)
      state.buffer[state.start + 1] = Swift.UInt8((value >> 8) & 0xff)

      state.start += 2
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start + 1 < state.end else {
        throw DecodingError.outOfBounds
      }

      var value: Swift.UInt16 = 0
      for i in 0..<2 {
        value |= Swift.UInt16(state.buffer[state.start + i]) << (8 * i)
      }

      state.start += 2

      return value
    }
  }

  public struct UInt16BE: Codec {
    public typealias Value = Swift.UInt16

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 2
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeBigEndian(&state, value, 2)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readBigEndian(&state, 2)
    }
  }

  public struct UInt32: Codec {
    public typealias Value = Swift.UInt32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 4
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      guard state.start + 3 < state.end else {
        throw EncodingError.outOfBounds
      }

      state.buffer[state.start] = Swift.UInt8(value & 0xff)
      state.buffer[state.start + 1] = Swift.UInt8((value >> 8) & 0xff)
      state.buffer[state.start + 2] = Swift.UInt8((value >> 16) & 0xff)
      state.buffer[state.start + 3] = Swift.UInt8((value >> 24) & 0xff)

      state.start += 4
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start + 3 < state.end else {
        throw DecodingError.outOfBounds
      }

      var value: Swift.UInt32 = 0
      for i in 0..<4 {
        value |= Swift.UInt32(state.buffer[state.start + i]) << (8 * i)
      }

      state.start += 4

      return value
    }
  }

  public struct UInt32BE: Codec {
    public typealias Value = Swift.UInt32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 4
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeBigEndian(&state, value, 4)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readBigEndian(&state, 4)
    }
  }

  public struct UInt64: Codec {
    public typealias Value = Swift.UInt64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 8
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      guard state.start + 7 < state.end else {
        throw EncodingError.outOfBounds
      }

      state.buffer[state.start] = Swift.UInt8(value & 0xff)
      state.buffer[state.start + 1] = Swift.UInt8((value >> 8) & 0xff)
      state.buffer[state.start + 2] = Swift.UInt8((value >> 16) & 0xff)
      state.buffer[state.start + 3] = Swift.UInt8((value >> 24) & 0xff)
      state.buffer[state.start + 4] = Swift.UInt8((value >> 32) & 0xff)
      state.buffer[state.start + 5] = Swift.UInt8((value >> 40) & 0xff)
      state.buffer[state.start + 6] = Swift.UInt8((value >> 48) & 0xff)
      state.buffer[state.start + 7] = Swift.UInt8((value >> 56) & 0xff)

      state.start += 8
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start + 7 < state.end else {
        throw DecodingError.outOfBounds
      }

      var value: Swift.UInt64 = 0
      for i in 0..<8 {
        value |= Swift.UInt64(state.buffer[state.start + i]) << (8 * i)
      }

      state.start += 8

      return value
    }
  }

  public struct UInt64BE: Codec {
    public typealias Value = Swift.UInt64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 8
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeBigEndian(&state, value, 8)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readBigEndian(&state, 8)
    }
  }

  public struct UInt: Codec {
    public typealias Value = Swift.UInt

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end +=
        value <= 0xfc
        ? 1
        : value <= 0xffff
          ? 3
          : value <= 0xffff_ffff
            ? 5
            : 9
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      if value <= 0xfc {
        return try UInt8().encode(&state, Swift.UInt8(value))
      }

      guard state.start < state.end else {
        throw EncodingError.outOfBounds
      }

      if value <= 0xffff {
        state.buffer[state.start] = 0xfd

        state.start += 1

        return try UInt16().encode(&state, Swift.UInt16(value))
      }

      if value <= 0xffff_ffff {
        state.buffer[state.start] = 0xfe

        state.start += 1

        return try UInt32().encode(&state, Swift.UInt32(value))
      }

      state.buffer[state.start] = 0xff

      state.start += 1

      return try UInt64().encode(&state, Swift.UInt64(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start < state.end else {
        throw DecodingError.outOfBounds
      }

      let value = try UInt8().decode(&state)

      if value <= 0xfc {
        return Swift.UInt(value)
      }

      if value == 0xfd {
        return Swift.UInt(try UInt16().decode(&state))
      }

      if value == 0xfe {
        return Swift.UInt(try UInt32().decode(&state))
      }

      return Swift.UInt(try UInt64().decode(&state))
    }
  }

  public struct UIntBE: Codec {
    public typealias Value = Swift.UInt

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt().preencode(&state, value)
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      if value <= 0xfc {
        return try UInt8().encode(&state, Swift.UInt8(value))
      }

      guard state.start < state.end else {
        throw EncodingError.outOfBounds
      }

      if value <= 0xffff {
        state.buffer[state.start] = 0xfd

        state.start += 1

        return try UInt16BE().encode(&state, Swift.UInt16(value))
      }

      if value <= 0xffff_ffff {
        state.buffer[state.start] = 0xfe

        state.start += 1

        return try UInt32BE().encode(&state, Swift.UInt32(value))
      }

      state.buffer[state.start] = 0xff

      state.start += 1

      return try UInt64BE().encode(&state, Swift.UInt64(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      guard state.start < state.end else {
        throw DecodingError.outOfBounds
      }

      let value = try UInt8().decode(&state)

      if value <= 0xfc {
        return Swift.UInt(value)
      }

      if value == 0xfd {
        return Swift.UInt(try UInt16BE().decode(&state))
      }

      if value == 0xfe {
        return Swift.UInt(try UInt32BE().decode(&state))
      }

      return Swift.UInt(try UInt64BE().decode(&state))
    }
  }

  public struct Int8: Codec {
    public typealias Value = Swift.Int8

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt8().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt8().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt8().decode(&state))
    }
  }

  public struct Int16: Codec {
    public typealias Value = Swift.Int16

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt16().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt16().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt16().decode(&state))
    }
  }

  public struct Int16BE: Codec {
    public typealias Value = Swift.Int16

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt16BE().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt16BE().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt16BE().decode(&state))
    }
  }

  public struct Int32: Codec {
    public typealias Value = Swift.Int32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt32().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt32().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt32().decode(&state))
    }
  }

  public struct Int32BE: Codec {
    public typealias Value = Swift.Int32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt32BE().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt32BE().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt32BE().decode(&state))
    }
  }

  public struct Int64: Codec {
    public typealias Value = Swift.Int64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt64().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt64().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt64().decode(&state))
    }
  }

  public struct Int64BE: Codec {
    public typealias Value = Swift.Int64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt64BE().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt64BE().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt64BE().decode(&state))
    }
  }

  public struct Int: Codec {
    public typealias Value = Swift.Int

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt().decode(&state))
    }
  }

  public struct IntBE: Codec {
    public typealias Value = Swift.Int

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UIntBE().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UIntBE().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UIntBE().decode(&state))
    }
  }
}

extension Primitive {
  public struct UInt24: Codec {
    public typealias Value = Swift.UInt32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 3
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeLittleEndian(&state, value, 3)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readLittleEndian(&state, 3)
    }
  }

  public struct UInt40: Codec {
    public typealias Value = Swift.UInt64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 5
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeLittleEndian(&state, value, 5)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readLittleEndian(&state, 5)
    }
  }

  public struct UInt48: Codec {
    public typealias Value = Swift.UInt64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 6
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeLittleEndian(&state, value, 6)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readLittleEndian(&state, 6)
    }
  }

  public struct UInt56: Codec {
    public typealias Value = Swift.UInt64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      state.end += 7
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try writeLittleEndian(&state, value, 7)
    }

    public func decode(_ state: inout State) throws -> Value {
      try readLittleEndian(&state, 7)
    }
  }

  public struct Int24: Codec {
    public typealias Value = Swift.Int32

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt24().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt24().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt24().decode(&state))
    }
  }

  public struct Int40: Codec {
    public typealias Value = Swift.Int64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt40().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt40().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt40().decode(&state))
    }
  }

  public struct Int48: Codec {
    public typealias Value = Swift.Int64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt48().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt48().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt48().decode(&state))
    }
  }

  public struct Int56: Codec {
    public typealias Value = Swift.Int64

    public init() {}

    public func preencode(_ state: inout State, _ value: Value) {
      UInt56().preencode(&state, zigZagEncode(value))
    }

    public func encode(_ state: inout State, _ value: Value) throws {
      try UInt56().encode(&state, zigZagEncode(value))
    }

    public func decode(_ state: inout State) throws -> Value {
      return zigZagDecode(try UInt56().decode(&state))
    }
  }
}

private func writeLittleEndian<V: FixedWidthInteger>(
  _ state: inout State, _ value: V, _ bytes: Int
) throws {
  guard value >> (8 * bytes) == 0 else {
    throw EncodingError.outOfRange
  }

  guard state.remaining >= bytes else {
    throw EncodingError.outOfBounds
  }

  for i in 0..<bytes {
    state.buffer[state.start + i] = UInt8(truncatingIfNeeded: value >> (8 * i))
  }

  state.start += bytes
}

private func readLittleEndian<V: FixedWidthInteger>(
  _ state: inout State, _ bytes: Int
) throws -> V {
  guard state.remaining >= bytes else {
    throw DecodingError.outOfBounds
  }

  var value: V = 0

  for i in 0..<bytes {
    value |= V(state.buffer[state.start + i]) << (8 * i)
  }

  state.start += bytes

  return value
}

private func writeBigEndian<V: FixedWidthInteger>(
  _ state: inout State, _ value: V, _ bytes: Int
) throws {
  guard value >> (8 * bytes) == 0 else {
    throw EncodingError.outOfRange
  }

  guard state.remaining >= bytes else {
    throw EncodingError.outOfBounds
  }

  for i in 0..<bytes {
    state.buffer[state.start + i] = UInt8(truncatingIfNeeded: value >> (8 * (bytes - 1 - i)))
  }

  state.start += bytes
}

private func readBigEndian<V: FixedWidthInteger>(
  _ state: inout State, _ bytes: Int
) throws -> V {
  guard state.remaining >= bytes else {
    throw DecodingError.outOfBounds
  }

  var value: V = 0

  for i in 0..<bytes {
    value = value << 8 | V(state.buffer[state.start + i])
  }

  state.start += bytes

  return value
}

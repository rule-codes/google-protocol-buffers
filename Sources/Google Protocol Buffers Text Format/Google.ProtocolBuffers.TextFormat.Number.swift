internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat {

    enum Number {

        case decimal(String)

        case octal(String)

        case hexadecimal(String)

        case float(String)
    }
}

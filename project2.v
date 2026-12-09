module full_adder(input a_in, b_in, carry_in, output sum, carry_out);
    wire w1, w2, w3;
    xor (w1, a_in, b_in);
    xor (sum, w1, carry_in);
    and (w2, a_in, b_in);
    and (w3, w1, carry_in);
    or  (carry_out, w2, w3);
endmodule

module ripple_carry_adder_4bit (
    input [3:0] a_in,
    input [3:0] b_in,
    input carry_in,
    output [3:0] sum,
    output carry_out
);
    wire [2:0] C;
    full_adder FA0 (a_in[0], b_in[0], carry_in,  sum[0], C[0]);
    full_adder FA1 (a_in[1], b_in[1], C[0], sum[1], C[1]);
    full_adder FA2 (a_in[2], b_in[2], C[1], sum[2], C[2]);
    full_adder FA3 (a_in[3], b_in[3], C[2], sum[3], carry_out);
endmodule

module ripple_carry_adder_16bit (
    input [15:0] a_in,
    input [15:0] b_in,
    input carry_in,
    output [15:0] sum,
    output carry_out
);
    wire c1, c2, c3;
    ripple_carry_adder_4bit add0 (a_in[3:0], b_in[3:0], carry_in, sum[3:0], c1);
    ripple_carry_adder_4bit add1 (a_in[7:4], b_in[7:4], c1, sum[7:4], c2);
    ripple_carry_adder_4bit add2 (a_in[11:8], b_in[11:8], c2, sum[11:8], c3);
    ripple_carry_adder_4bit add3 (a_in[15:12], b_in[15:12], c3, sum[15:12], carry_out);
endmodule

module bin_to_7seg(
    input [3:0] bin,
    output reg [6:0] seg
);
    always @(*) begin
        case(bin)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end
endmodule

module top_16bit_adder (
    input [15:0] a,
    input [15:0] b,
    input cin,
    output [6:0] seg0,
    output [6:0] seg1,
    output [6:0] seg2,
    output [6:0] seg3,
    output [6:0] seg4
);
    wire [15:0] sum;
    wire cout;
    wire [19:0] full_result;
    wire [3:0] units, tens, hundreds, thousands, ten_thousands;
    
    ripple_carry_adder_16bit adder(a, b, cin, sum, cout);
    
    assign full_result = {cout, sum};
    
    assign units = full_result % 10;
    assign tens = (full_result / 10) % 10;
    assign hundreds = (full_result / 100) % 10;
    assign thousands = (full_result / 1000) % 10;
    assign ten_thousands = (full_result / 10000) % 10;
    
    bin_to_7seg u0(units, seg0);
    bin_to_7seg u1(tens, seg1);
    bin_to_7seg u2(hundreds, seg2);
    bin_to_7seg u3(thousands, seg3);
    bin_to_7seg u4(ten_thousands, seg4);
endmodule

module subtractor_16bit (
    input [15:0] a,
    input [15:0] b,
    output [15:0] result,
    output borrow
);
    wire [15:0] b_complement;
    wire [15:0] sum;
    wire cout;
    
    assign b_complement = ~b + 1'b1;
    ripple_carry_adder_16bit sub(a, b_complement, 1'b0, sum, cout);
    
    assign result = sum;
    assign borrow = ~cout;
endmodule

module multiplier_16bit (
    input [15:0] a,
    input [15:0] b,
    output reg [15:0] product
);
    integer i;
    
    always @(*) begin
        product = 16'b0;
        for (i = 0; i < b; i = i + 1) begin
            product = product + a;
        end
    end
endmodule

module divider_16bit (
    input [15:0] dividend,
    input [15:0] divisor,
    output reg [15:0] quotient,
    output reg [15:0] remainder
);
    reg [15:0] temp_dividend;
    wire [15:0] sub_result;
    wire borrow;
    integer i;
    
    subtractor_16bit sub_inst ( temp_dividend, divisor, sub_result, borrow);
    
    always @(*) begin
        if (divisor == 16'b0) begin
            quotient = 16'hFFFF;
            remainder = 16'hFFFF;
        end
        else begin
            quotient = 16'b0;
            temp_dividend = dividend;
            
            for (i = 0; i < 65536; i = i + 1) begin
                if (borrow == 0) begin
                    #1;
                    temp_dividend = sub_result;
                    quotient = quotient + 1'b1;
                end
            end
            remainder = temp_dividend;
        end
    end
endmodule

module calculator_8bit (
    input [7:0] a,
    input [7:0] b,
    input [1:0] operation,
    output reg [15:0] result,
    output reg error
);
    wire [15:0] sum_16bit, sub_result, mul_result, div_quotient, div_remainder;
    wire cout_add, borrow;
    wire [15:0] a_extended = {8'b0, a};
    wire [15:0] b_extended = {8'b0, b};    

    
    ripple_carry_adder_16bit adder(a_extended, b_extended, 1'b0, sum_16bit, cout_add);
    subtractor_16bit subtractor(a_extended, b_extended, sub_result, borrow);
    multiplier_16bit multiplier(a_extended, b_extended, mul_result);
    divider_16bit divider(a_extended, b_extended, div_quotient, div_remainder);
    
    always @(*) begin
        error = 1'b0;
        case(operation) //00:sum, 01:sub, 10:mul, 11:div
            2'b00: result = sum_16bit;
            2'b01: result = sub_result;
            2'b10: result = mul_result;
            2'b11: begin
                if (b == 8'b0) begin
                    result = 16'hFFFF;
                    error = 1'b1;
                end
                else begin
                   result = div_quotient;// result = {8'b0, div_quotient[7:0]};
                end
            end
            default: begin
                result = 16'b0;
                error = 1'b1;
            end
        endcase
    end
endmodule

module calculator_8bit_with_display (
    input [7:0] a,
    input [7:0] b,
    input [1:0] operation,
    output [6:0] seg0,
    output [6:0] seg1,
    output [6:0] seg2,
    output [6:0] seg3,
    output [6:0] seg4,
    output  error
);
    wire [15:0] result;
    wire [19:0] full_result;
    wire [3:0] units, tens, hundreds, thousands, ten_thousands;
    
    calculator_8bit calc(a, b, operation, result, error);
    
    assign full_result = {4'b0, result};
    
    assign units = full_result % 10;
    assign tens = (full_result / 10) % 10;
    assign hundreds = (full_result / 100) % 10;
    assign thousands = (full_result / 1000) % 10;
    assign ten_thousands = (full_result / 10000) % 10;
    
    bin_to_7seg dig0(units, seg0);
    bin_to_7seg dig1(tens, seg1);
    bin_to_7seg dig2(hundreds, seg2);
    bin_to_7seg dig3(thousands, seg3);
    bin_to_7seg dig4(ten_thousands, seg4);
endmodule

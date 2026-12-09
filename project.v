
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
            4'd0: seg = 7'b0000001;
            4'd1: seg = 7'b1001111;
            4'd2: seg = 7'b0010010;
            4'd3: seg = 7'b0000110;
            4'd4: seg = 7'b1001100;
            4'd5: seg = 7'b0100100;
            4'd6: seg = 7'b0100000;
            4'd7: seg = 7'b0001111;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0000100;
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

module testbench_calculator;

    reg [7:0] a, b;
    reg [1:0] operation;
    
    wire [6:0] seg0, seg1, seg2, seg3, seg4;
    wire error;

    calculator_8bit_with_display uut( a, b, operation, seg0, seg1, seg2, seg3, seg4, error);

    initial begin
        $display("\n");
        $display("   a   |   b   | op | result | error |     7-Segment Display     | operation");
       
        operation = 2'b00; a = 8'd10; b = 8'd20; #10;
        $display(" %3d   | %3d   | 00 |  %3d   |   %b   |   %b %b %b %b %b   |   ADD", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b00; a = 8'd255; b = 8'd1; #10;
        $display(" %3d   | %3d   | 00 |  %3d   |   %b   |   %b %b %b %b %b   |   ADD", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b01; a = 8'd50; b = 8'd20; #10;
        $display(" %3d   | %3d   | 01 |  %3d   |   %b   |   %b %b %b %b %b   |   SUB", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b01; a = 8'd20; b = 8'd50; #10;
        $display(" %3d   | %3d   | 01 |  %3d   |   %b   |   %b %b %b %b %b   |   SUB", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b10; a = 8'd5; b = 8'd6; #10;
        $display(" %3d   | %3d   | 10 |  %3d   |   %b   |   %b %b %b %b %b   |   MUL", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b10; a = 8'd15; b = 8'd10; #10;
        $display(" %3d   | %3d   | 10 |  %3d   |   %b   |   %b %b %b %b %b   |   MUL", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b11; a = 8'd20; b = 8'd5; #10;
        $display(" %3d   | %3d   | 11 |  %3d   |   %b   |   %b %b %b %b %b   |   DIV", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        operation = 2'b11; a = 8'd100; b = 8'd0; #10;
        $display(" %3d   | %3d   | 11 |  %3d   |   %b   |   %b %b %b %b %b   |   DIV", 
                 a, b, uut.calc.result, error, seg4, seg3, seg2, seg1, seg0);
        
        $finish;
    end

endmodule

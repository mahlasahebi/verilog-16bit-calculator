module testbench;

    reg [15:0] a, b;
    reg cin;
    
    wire [6:0] seg0, seg1, seg2, seg3, seg4;

    top_16bit_adder uut(a , b, cin, seg0, seg1, seg2, seg3, seg4);

    initial begin
        $display("    a     |     b    | cin |  result  |   seg0  |   seg1  |   seg2  |   seg3  |  seg4");
       
        cin = 0;
        a = 16'd1000; b = 16'd2000;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        a = 16'd50000; b = 16'd10000;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        a = 16'd65535; b = 16'd1;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        a = 16'd12345; b = 16'd54321;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        a = 16'd0; b = 16'd0;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        a = 16'd99; b = 16'd1;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        cin = 1;
        a = 16'd100; b = 16'd200;
        #10;
        $display(" %8d | %8d |  %1d  | %8d | %b | %b | %b | %b | %b", 
                 a, b, cin, {uut.cout, uut.sum}, seg0, seg1, seg2, seg3, seg4);
        
        $finish;
    end

endmodule

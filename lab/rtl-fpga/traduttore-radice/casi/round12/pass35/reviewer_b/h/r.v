module rtb; reg [47:0] x; wire [8:0] y; rec #(8,6) u(x, y); initial begin x = {8{6'd5}}; #1 $display("rec with 8 numbers worth 5: %0d", y); end endmodule

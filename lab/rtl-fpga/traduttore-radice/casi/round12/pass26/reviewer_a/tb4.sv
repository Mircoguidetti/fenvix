module tb4; wire [15:0] y; wire [2:0] t; a4 x(1'b0, y, t); initial begin #1 $display("y=%0d", y); $finish; end endmodule

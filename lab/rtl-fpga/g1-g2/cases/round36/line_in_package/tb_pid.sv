module tb; reg clk=0; reg [7:0] d=8'd5; wire [7:0] q; c dut(.clk(clk),.d(d),.q(q));
initial begin #5 clk=1; #5 $display("q %0d ID_A %0d ID_B %0d sum ok %0d", q, ids::ID_A, ids::ID_B, q == d + 8'(ids::ID_A)); $finish; end endmodule

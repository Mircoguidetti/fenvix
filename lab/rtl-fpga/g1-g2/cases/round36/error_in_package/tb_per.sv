module tb; reg clk=0; reg [7:0] d=8'd5; wire [7:0] q; c dut(.clk(clk),.d(d),.q(q));
initial begin #5 clk=1; #5 $display("q %0d", q); chk::expect_eq(q, 7); #1 $finish; end endmodule

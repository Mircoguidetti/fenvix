module tb; reg clk = 0; reg [7:0] d = 8'd9; wire [7:0] q, v;
 slow dut(clk, d, q, v);
 initial begin repeat (4) begin #5 clk = 1; #5 clk = 0; $display("%0d %h", q, v); end $finish; end
endmodule

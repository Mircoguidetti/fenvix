module a4(input clk, input signed [31:0] a, output logic [31:0] y);
 logic signed [31:0] m; 
 always_comb begin m = 32'sh80000000; y = a ^ (m / -32'sd1); end
endmodule

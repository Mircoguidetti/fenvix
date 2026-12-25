module n2(input clk, input [1:0] i, output logic signed [31:0] y);
 function automatic logic signed [31:0] tb(input [1:0] k); case (k) 0: return 32'sh80000000; 1: return -32'sd1; 2: return 100; default: return 0; endcase endfunction
 always_ff @(posedge clk) y <= tb(i) / tb(2'(~i) ^ 2'd2);
endmodule

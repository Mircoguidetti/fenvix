module n2(input clk, input [3:0] v, input [3:0][7:0] d, output logic [7:0] q0, q1);
 function automatic logic [15:0] mm(input logic [3:0][7:0] x); logic [7:0] a, b; a = '1; b = '1; for (int i = 0; i < 4; i++) if (x[i] < a) begin logic [7:0] t; t = a; a = x[i]; b = t; end else if (x[i] < b) b = x[i]; return {a, b}; endfunction
 always_ff @(posedge clk) q0 <= mm(d) >> 8;
 always_ff @(posedge clk) q1 <= 8'(mm(d ^ {4{q0}})) + q0;
endmodule

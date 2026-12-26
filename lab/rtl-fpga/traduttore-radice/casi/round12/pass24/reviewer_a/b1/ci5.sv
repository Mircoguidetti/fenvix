module ci5(input clk, input [3:0] x, input bit [3:0] q, output logic w, output logic v, output logic u, output logic [1:0] t);
function automatic logic m(input bit [3:0] a, b); return a ==? b; endfunction
assign w = !m(x,q); 
always_comb begin v = m(x,q); v = !v; end
always_ff @(posedge clk) if (m(x,q)) u <= 0; else u <= 1;
always_ff @(posedge clk) begin if (m(x,q)) begin end else t <= t + 1; end
endmodule

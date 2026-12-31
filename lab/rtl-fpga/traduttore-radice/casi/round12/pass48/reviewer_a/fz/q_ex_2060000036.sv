module q_ex_2060000036(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
function automatic logic [7:0] f(input logic push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w); logic [7:0] nx; nx = w; nx = nx + 1; if (k > 3'd4) begin if ((w == 8'd3 || pop)) begin if (empty) begin nx = {nx[3:0], w[7:4]}; return nx + 1; end end end nx = nx ^ (nx >> 1); return nx; endfunction
assign y = f(push, pop, full, empty, k, a, w); always_ff @(posedge clk) q <= y; endmodule

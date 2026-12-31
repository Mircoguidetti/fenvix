module q_ex_2060000041(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
function automatic logic [7:0] f(input logic push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w); logic [7:0] nx; nx = w; if (!(empty)) begin if (full) begin nx = nx >> 1; return {nx[3:0], w[7:4]}; end nx = 8'd7; end nx = nx ^ a; nx = nx >> 1; nx = nx ^ (nx >> 1); return nx; endfunction
assign y = f(push, pop, full, empty, k, a, w); always_ff @(posedge clk) q <= y; endmodule

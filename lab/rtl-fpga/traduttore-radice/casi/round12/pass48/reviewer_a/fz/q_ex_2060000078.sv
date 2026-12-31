module q_ex_2060000078(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
function automatic logic [7:0] f(input logic push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w); logic [7:0] nx; nx = w; nx = nx ^ a; if (!(pop)) begin nx = nx >> 1; if (pop) begin nx = nx ^ a; return {nx[3:0], w[7:4]}; end end nx = nx + 8'd1; return nx; endfunction
assign y = f(push, pop, full, empty, k, a, w); always_ff @(posedge clk) q <= y; endmodule

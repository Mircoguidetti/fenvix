module q_ex_2060000207(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
function automatic logic [7:0] f(input logic push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w); logic [7:0] nx; nx = w; if ((!(k == 3'd2) || !(k > 3'd4))) begin if (full) begin nx = nx >> 1; return a; end nx = w; end nx = nx + 8'd1; return nx; endfunction
assign y = f(push, pop, full, empty, k, a, w); always_ff @(posedge clk) q <= y; endmodule

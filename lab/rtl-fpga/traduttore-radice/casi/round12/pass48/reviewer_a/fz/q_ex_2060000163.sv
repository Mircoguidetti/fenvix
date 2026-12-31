module q_ex_2060000163(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
function automatic logic [7:0] f(input logic push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w); logic [7:0] nx; nx = w; nx = nx >> 1; if (k == 3'd2) begin if ((full || !(push))) begin nx = nx + 1; end if (full) begin nx = nx - 8'd3; return nx >> 1; end end nx = nx + 8'd1; return nx; endfunction
assign y = f(push, pop, full, empty, k, a, w); always_ff @(posedge clk) q <= y; endmodule

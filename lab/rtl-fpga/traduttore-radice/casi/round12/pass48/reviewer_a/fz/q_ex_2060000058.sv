module q_ex_2060000058(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; for (int i = 0; i < 3; i++) begin if (pop) begin if (full) begin nx = a; continue; end end if (pop) nx = ~nx; end y = nx; end always_ff @(posedge clk) q <= y; endmodule

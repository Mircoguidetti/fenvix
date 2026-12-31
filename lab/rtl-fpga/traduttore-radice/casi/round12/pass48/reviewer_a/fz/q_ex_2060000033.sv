module q_ex_2060000033(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; for (int i = 0; i < 3; i++) begin if ((!(pop) || !(push))) begin nx = nx >> 1; if (pop) begin nx = 8'd7; continue; end nx = a; end if (pop) nx = ~nx; end y = nx; end always_ff @(posedge clk) q <= y; endmodule

module q_ex_2060000147(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; begin : o if (w == 8'd3) begin if ((k > 3'd4 || !(pop))) begin if (pop) disable o; end end if (pop) nx = ~nx; end nx = nx + 8'd5; y = nx; end always_ff @(posedge clk) q <= y; endmodule

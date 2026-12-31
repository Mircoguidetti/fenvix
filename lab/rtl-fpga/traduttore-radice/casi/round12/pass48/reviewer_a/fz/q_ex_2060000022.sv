module q_ex_2060000022(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; begin : o nx = nx + 1; if (k == 3'd2) begin if (!(pop)) begin nx = nx >> 1; disable o; end end if (pop) nx = ~nx; end nx = nx + 8'd5; y = nx; end always_ff @(posedge clk) q <= y; endmodule

module q_ex_2060000109(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; begin : o nx = w; if (full) begin if (!(w == 8'd3)) begin nx = a; disable o; end end nx = nx + 8'd1; end nx = nx + 8'd5; y = nx; end always_ff @(posedge clk) q <= y; endmodule

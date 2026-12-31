module q_ex_2060000045(input logic clk, push, pop, full, empty, input logic [2:0] k, input logic [7:0] a, w, output logic [7:0] y, q);
logic [7:0] nx; always_comb begin nx = w; for (int i = 0; i < 3; i++) begin nx = a; if ((pop || k == 3'd2)) begin if (full) begin nx = a; continue; end nx = nx - 8'd3; end nx = nx ^ (nx >> 1); end y = nx; end always_ff @(posedge clk) q <= y; endmodule

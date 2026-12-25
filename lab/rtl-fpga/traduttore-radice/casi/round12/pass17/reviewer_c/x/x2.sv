module t(input clk, input [7:0] d, output logic y); localparam logic [7:0] L [2] = '{8'd3, 8'd200}; always_comb begin y = 0; for (int i = 0; i < 4; i++) if (8'(d + i) inside {L}) y = 1; end endmodule

module t_msk(input clk, input [7:0] a, output logic [7:0] o); localparam N = 5; always_comb o = a & ((1 << N) - 1) | ~((8'd1 << N) - 8'd1) >> 2; endmodule

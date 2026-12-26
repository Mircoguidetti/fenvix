module t_part0(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] p [4]; assign p[0] = d; always_ff @(posedge clk) for (int i=1;i<4;i++) p[i] <= p[i-1]; assign o = p[3]; endmodule

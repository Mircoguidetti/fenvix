module t(input clk, input [7:0] d, output logic [7:0] o);
logic [7:0] p[4][2]; 
always_ff @(posedge clk) begin p[0] <= '{d, ~d}; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign o = p[3][0] ^ p[2][1]; endmodule

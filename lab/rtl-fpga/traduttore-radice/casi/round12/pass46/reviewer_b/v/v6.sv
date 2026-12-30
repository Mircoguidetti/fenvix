module v6 (input clk, rst, input [3:0] a, input [31:0] d, input [3:0] be, input we, output logic [31:0] q, output logic [31:0] q2);
 (* ram_style = "block" *) logic [3:0][7:0] m [16]; initial for (int i=0;i<16;i++) m[i] = {4{8'(i*3)}}; logic [3:0] ar; always_ff @(posedge clk) begin foreach (be[i]) if (we & be[i]) m[a][i] <= d[8*i+:8]; ar <= a; q2 <= m[a]; end assign q = m[ar]; endmodule

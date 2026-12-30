module t(input clk, rst_n, input [31:0] cfg, input [7:0] d, output logic [7:0] q, r);
// an interrupt that rises only for one value of 32 bits, together with a tied signal
wire hit = cfg == 32'hCAFE_0123, z = 1'b0;
always @(hit or posedge z) q = d;
always @(posedge clk or posedge hit) if (hit) r <= 0; else r <= d;
endmodule

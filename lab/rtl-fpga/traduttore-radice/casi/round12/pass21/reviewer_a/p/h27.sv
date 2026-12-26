
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam [7:0] K=8'b1???_????; generate if (K==8'h80) begin : A assign g=1; end else begin : B assign g=0; end endgenerate logic z; always_comb casez(a) K: z=1; default: z=0; endcase assign h=0;
endmodule

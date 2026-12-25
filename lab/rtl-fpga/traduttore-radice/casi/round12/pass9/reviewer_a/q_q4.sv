module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] o);
wire [7:0] w; genvar i; generate for(i=0;i<8;i++) begin:g bufif1 (w[i], d[i], 1'b1); end endgenerate
always @(posedge clk) begin int i; o<=0; i=0; while (i<8) begin if (w[i]) begin o[i]<=1; break; end i++; end end endmodule

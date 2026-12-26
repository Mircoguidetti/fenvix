module v4(input clk, input [3:0] a, input [3:0] b, output logic [7:0] y, output logic [2:0] z, output logic v);
  always_comb begin z = '0; v = 0; casez ({a, b}) 8'b1???_????: z = 7; 8'b01??_???1: z = 6; 8'b0?1?_1???: begin z = 5; v = 1; end 8'b0000_0000: ; default: z = {1'b0, a[1:0]}; endcase end
  always @(posedge clk) begin case (1'b1) a[0]: y <= y + 1; b[0]: y <= y - 1; (a == b): y <= 8'hff; default: y <= {y[6:0], y[7]}; endcase end
endmodule

module q(input clk, input [1:0] s, input [3:0] d, output reg [3:0] a, b, c, e, f);
 always_ff @(posedge clk) unique case (s) 2'd0: a <= d; 2'd1: a <= 4'd7; endcase
 always_ff @(posedge clk) priority case (s) 2'd0: b <= d; 2'd1: b <= 4'd7; endcase
 always_ff @(posedge clk) unique0 case (s) 2'd0: c <= d; 2'd1: c <= 4'd7; endcase
 always_ff @(posedge clk) unique if (s==0) e <= d; else if (s==1) e <= 4'd7;
 always_ff @(posedge clk) case (s) 2'd0: f <= d; 2'd0: f<=4'd1; 2'd1: f <= 4'd7; 2'd2: f<=4'd2; endcase
endmodule

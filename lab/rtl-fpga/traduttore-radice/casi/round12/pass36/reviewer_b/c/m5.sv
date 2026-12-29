module m5(input clk, input v, input signed [3:0] w, input signed [7:0] h, output logic signed [7:0] y);
always_ff @(posedge clk) if (v) y <= h + $signed({1'b0,{4{v}}}) * w;
endmodule

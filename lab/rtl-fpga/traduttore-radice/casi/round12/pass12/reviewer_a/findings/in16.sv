module in16(input clk, input [7:0] d, output logic [7:0] q, output logic [3:0] st);
 initial begin st = 0; st <= 4'd3; end wire go = st == 0; always_ff @(posedge clk) st <= st + 1;
 always_ff @(posedge clk or posedge go) if (go) q <= 8'd5; else q <= q + d;
endmodule

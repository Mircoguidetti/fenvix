module v9(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [7:0] x; always_ff @(posedge clk) if ($rose(en)) x <= x + 1; 
always_ff @(posedge clk) q <= $past(x) + $past(en); 
always_ff @(posedge en) r <= {$stable(clk), $sampled(x[6:0])};
endmodule

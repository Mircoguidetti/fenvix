module c07(input logic clk, input logic [3:0] d, output logic [7:0] q); logic [3:0] p, n; always_ff @(posedge clk) p <= d; always_ff @(negedge clk) n <= d; assign q = clk ? {n,p} : {p,n};
endmodule

module k2(input clk, rst_n, input [7:0] d, output logic [7:0] q, output logic dv, output logic [7:0] r);
logic [2:0] div; logic cko; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div <= div + 1; assign cko = div[1];
logic r1, r2; always_ff @(posedge cko or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1};
always_ff @(posedge cko or negedge r2) if (!r2) q <= 0; else q <= q + d; assign dv = r2; always_ff @(posedge clk) r <= q;
endmodule

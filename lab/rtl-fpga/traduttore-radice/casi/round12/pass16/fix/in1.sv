module in1(input clk, input [7:0] v, input signed [7:0] s, output logic y, z);
 localparam logic [7:0] C [2] = '{8'h0f, 8'h03}; logic [7:0] m [3]; logic signed [3:0] n [2];
 always_ff @(posedge clk) begin m[v[1:0]] <= v; n[v[0]] <= s[3:0]; end
 assign z = v inside {C, 8'h77, m}; assign y = s inside {n};
endmodule

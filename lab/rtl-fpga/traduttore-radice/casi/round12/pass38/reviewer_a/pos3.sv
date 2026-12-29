module avg_none(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = v[(i + n) >> 1];
endmodule
module sum_none(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = v[s + t];
endmodule
module avg_eqk(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (i == 8'd200) ? v[(i + n) >> 1] : 1'b0;
endmodule
module sum_eqk(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (s == 8'd200) ? v[s + t] : 1'b0;
endmodule
module avg_eqn(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (i == n + 8'd3) ? v[(i + n) >> 1] : 1'b0;
endmodule
module sum_eqn(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (s == t + 8'd3) ? v[s + t] : 1'b0;
endmodule
module avg_rng(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (i >= 8'd200 && i < 8'd204) ? v[(i + n) >> 1] : 1'b0;
endmodule
module sum_rng(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (s >= 8'd200 && s < 8'd204) ? v[s + t] : 1'b0;
endmodule
module avg_rng2(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (i > 8'd130 && i <= 8'd133 && n >= 8'd129) ? v[(i + n) >> 1] : 1'b0;
endmodule
module sum_rng2(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (s > 8'd130 && s <= 8'd133 && t >= 8'd129) ? v[s + t] : 1'b0;
endmodule
module avg_nz(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (i != 0) ? v[(i + n) >> 1] : 1'b0;
endmodule
module sum_nz(input logic [255:0] a, input logic [7:0] i, n, input logic signed [7:0] s,t, output logic y);
 logic [127:-128] v; assign v=a; assign y = (s != 0) ? v[s + t] : 1'b0;
endmodule

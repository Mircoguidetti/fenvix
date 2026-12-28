module t(input [7:0] u, input c, input [15:0] s, output logic [15:0] v, w, x, y); struct packed {logic signed [3:0] i; logic signed [3:0] j;} f; assign f = u; always_comb begin v = s; if (f.i >= 0) v[f.i] = c; end
always_comb begin w = s; w[f.j] = c; end
always_comb begin x = s; if (f.j >= 0) x[f.j] = c; end 
always_comb begin y = s; y[$signed(u[5:2])] = c; end endmodule

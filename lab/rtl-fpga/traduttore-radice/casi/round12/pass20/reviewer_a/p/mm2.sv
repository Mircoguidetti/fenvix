
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2][2]; assign m = '{'{a, b}, '{s, q}}; logic [7:0] n [2]; assign n = m[c]; assign o = {n[0], n[1]}; assign e = c ? {s, q} : {a, b};
endmodule

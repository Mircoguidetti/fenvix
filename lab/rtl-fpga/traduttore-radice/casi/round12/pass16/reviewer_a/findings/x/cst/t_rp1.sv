module t_rp1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [6:0] x=7'h55; always_ff @(posedge clk) o <= {11{x}}; assign p = {11{x}}; endmodule

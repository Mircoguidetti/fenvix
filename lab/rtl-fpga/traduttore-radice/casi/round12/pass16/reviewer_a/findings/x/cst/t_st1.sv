module t_st1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h123456789abcdef01234; always_ff @(posedge clk) o <= {<<8{x}}; assign p = {<<8{x}}; endmodule

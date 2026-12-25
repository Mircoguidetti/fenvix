module t_st3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h123456789abcdef01234; always_ff @(posedge clk) o <= {<<5{x}}; assign p = {<<5{x}}; endmodule

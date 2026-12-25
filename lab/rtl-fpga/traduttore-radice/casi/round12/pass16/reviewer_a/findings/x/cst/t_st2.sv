module t_st2(input clk, input e, output logic [79:0] o, output [31:0] p); wire [12:0] x=13'h1234; always_ff @(posedge clk) o <= {<<3{x}}; assign p = {<<3{x}}; endmodule

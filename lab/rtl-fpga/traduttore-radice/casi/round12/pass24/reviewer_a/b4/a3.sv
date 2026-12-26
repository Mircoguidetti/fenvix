module a3(input clk, rst_n, input signed [7:0] a, b, input [1:0] op, output logic signed [15:0] y, output logic [15:0] z, output logic ov);
typedef enum logic [1:0] {ADD, MUL, SHR, MAC} op_e; op_e o; assign o = op_e'(op); logic signed [16:0] acc;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= 0; y <= 0; end else begin unique case (o) ADD: y <= a + b; MUL: y <= a * b; SHR: y <= a >>> b[2:0]; MAC: begin acc <= acc + a * b; y <= acc[16:1]; end endcase end
assign z = o == ADD ? a - b : {a, b}; assign ov = (a + b) > 127 || (a + b) < -128;
endmodule

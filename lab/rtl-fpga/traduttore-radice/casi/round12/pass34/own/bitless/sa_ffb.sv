typedef struct {logic [6:0] a; logic v;} st;

module sa_ffb(input clk, input [6:0] d, output [6:0] q); logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r; st z [0:1], w [0:1]; always @(posedge clk) begin z = '{'{7'd1,1'b0},'{7'd2,1'b1}}; w = z; end endmodule

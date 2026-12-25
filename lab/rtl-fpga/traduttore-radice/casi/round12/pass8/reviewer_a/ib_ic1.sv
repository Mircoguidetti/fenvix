module ic1(input clk, input [7:0] a,b,c, output logic [63:0] y, z, output logic [127:0] w);
 typedef struct packed {logic [31:0] x; logic [31:0] y; logic [31:0] z; logic [31:0] w;} t; t s;
 always_ff @(posedge clk) begin s <= '{x: {32{a<b}}, y: ~32'(a==b), z: -32'(c>b), w: 32'(c)}; y <= 64'(s.x) + 64'(s.y); end
 assign w = s; assign z = {s.y, s.z};
endmodule

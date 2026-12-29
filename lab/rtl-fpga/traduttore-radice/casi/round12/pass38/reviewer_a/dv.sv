module d32(input logic signed [31:0] a,b, output logic signed [31:0] q, r); assign q=a/b; assign r=a%b; endmodule
module d33(input logic signed [31:0] a,b, output logic signed [32:0] q); assign q=a/b; endmodule
module d64(input logic signed [63:0] a,b, output logic signed [63:0] q,r); assign q=a/b; assign r=a%b; endmodule
module d16(input logic signed [15:0] a,b, output logic signed [15:0] q,r); assign q=a/b; assign r=a%b; endmodule
module d40(input logic signed [39:0] a,b, output logic signed [39:0] q,r); assign q=a/b; assign r=a%b; endmodule

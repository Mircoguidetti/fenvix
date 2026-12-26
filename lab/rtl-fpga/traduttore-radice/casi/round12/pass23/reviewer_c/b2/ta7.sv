
module ta7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int k); return (k inside {[-4:4]}); endfunction localparam L=f(2); assign y=L; assign e=1; endmodule 

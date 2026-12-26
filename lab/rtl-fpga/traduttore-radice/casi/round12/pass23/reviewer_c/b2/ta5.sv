
module ta5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int k); if(k inside {[-4:4]}) return 5; return 6; endfunction localparam L=f(2); assign y=L; assign e=5; endmodule 

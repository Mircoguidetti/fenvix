module q9(input logic [7:0] a,b, output logic [7:0] avg, avgr, output logic [8:0] s, output logic gt); assign avg=(a+b)>>1; assign avgr=(a+b+1)>>1; assign s=a+b; assign gt=(a-b)>0; endmodule

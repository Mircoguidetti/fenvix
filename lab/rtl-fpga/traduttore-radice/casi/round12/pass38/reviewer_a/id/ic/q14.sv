module q14(input logic [15:0] a, output logic [15:0] y); for(genvar i=0;i<4;i++) begin:g localparam int S=(i+1)%4; assign y[i*4+:4]=a[S*4+:4]; end endmodule

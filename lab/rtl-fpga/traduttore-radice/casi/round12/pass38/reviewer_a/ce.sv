module ce(input logic [7:0] a, output logic [7:0] y [0:23]);
 localparam logic [7:0] P [3:0] = '{8'd10,8'd20,8'd30,8'd40};
 localparam logic [7:0] Q [0:3] = '{8'd10,8'd20,8'd30,8'd40};
 localparam logic [7:0] R [4:1] = '{8'd10,8'd20,8'd30,8'd40};
 localparam logic [7:0] S [1:4] = '{8'd10,8'd20,8'd30,8'd40};
 localparam logic [7:0] T [0:3] = '{2:8'd30, default:8'd1};
 localparam logic [7:0] U [5] = '{8'd10,8'd20,8'd30,8'd40,8'd50};
 assign y[0]=P[0]; assign y[1]=P[1]; assign y[2]=P[3];
 assign y[3]=Q[0]; assign y[4]=Q[1]; assign y[5]=Q[3];
 assign y[6]=R[1]; assign y[7]=R[2]; assign y[8]=R[4];
 assign y[9]=S[1]; assign y[10]=S[2]; assign y[11]=S[4];
 assign y[12]=T[2]; assign y[13]=T[0]; assign y[14]=U[0]; assign y[15]=U[4];
 assign y[16]=a; assign y[17]=a; assign y[18]=a; assign y[19]=a; assign y[20]=a; assign y[21]=a; assign y[22]=a; assign y[23]=a;
endmodule

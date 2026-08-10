`timescale 1ns / 1ps
module AD5628series(
    input               sys_clk     , // 全局时钟50MHz
    input               I_rst_n     , // 复位信号，低电平有效

    input               I_tx_en     , // 发送使能信号
    input               start       , // 开始
    input       [31:0]  I_data_in   , // 要发送的数据
    output  reg         O_tx_done   , // 发送一个字节完毕标志位
    
    // 四线标准SPI信号定义
    output  reg         O_spi_sck   , // SPI时钟(2.5MHZ)
    output  reg         O_spi_cs    , // SPI片选信号
    output  reg         O_spi_mosi    // SPI输出，用来给从机发送数据          
);
    
reg [6:0]   R_tx_state  = 0;
reg         r_start_0   = 0;
reg         r_start_1   = 0;
wire        r_start        ; 

wire        I_clk          ;// SPI驱动时钟5MHZ
reg         R_I_clk        ;
reg [2:0]   cnt_I_clk      ;

// 分频计数
always @(posedge sys_clk) begin
    if(!I_rst_n)begin
        cnt_I_clk <= 1'b0            ;
    end
    else if(cnt_I_clk == 4)begin
        cnt_I_clk <= 1'b0            ;
    end
    else begin
        cnt_I_clk <= cnt_I_clk + 1'b1;
    end
end

// SPI标准时钟5MHz
always @(posedge sys_clk) begin
    if(!I_rst_n)begin
        R_I_clk <= 1'b1                 ;
    end
    else if(cnt_I_clk == 4)begin
        R_I_clk <= ~R_I_clk             ;
    end
    else begin
        R_I_clk <= R_I_clk              ;
    end
end
assign I_clk = R_I_clk                  ;
 
// 开始
always @(posedge I_clk)begin
    if(!I_rst_n)begin
        r_start_0    <=  1'b0;
        r_start_1    <=  1'b0;
    end
    else begin
        r_start_0  <=  start    ;
        r_start_1  <=  r_start_0;
    end
end
assign r_start = r_start_0 ^ r_start_1;

// 一段式状态机
always @(posedge I_clk) begin
    if(!I_rst_n)begin
        R_tx_state  <=  4'd0    ;
        O_spi_cs    <=  1'b1    ;
        O_spi_sck   <=  1'b1    ;
        O_spi_mosi  <=  1'b0    ;
        O_tx_done   <=  1'b0    ;
    end 
    else if(I_tx_en)begin // 发送使能信号打开的情况下
        case(R_tx_state)
            7'd1, 7'd3, 7'd5, 7'd7, 7'd9, 7'd11, 7'd13, 7'd15, 7'd17, 7'd19, 7'd21, 7'd23, 7'd25, 7'd27, 7'd29, 7'd31,
            7'd33, 7'd35, 7'd37, 7'd39, 7'd41, 7'd43, 7'd45, 7'd47, 7'd49, 7'd51, 7'd53, 7'd55, 7'd57, 7'd59, 7'd61 :
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_sck   <=  1'b0                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd0 :
                begin
                    if(r_start)begin
                        O_spi_cs    <=  1'b0                ;
                        O_spi_mosi  <=  I_data_in[31]       ;
                        O_spi_sck   <=  1'b1                ;
                        R_tx_state  <=  R_tx_state + 1'b1   ;
                        O_tx_done   <=  1'b0                ;
                    end
                    else begin
                        R_tx_state  <=  4'd0    ;
                        O_spi_cs    <=  1'b1    ;
                        O_spi_sck   <=  1'b1    ;
                        O_spi_mosi  <=  1'b0    ;
                        O_tx_done   <=  1'b0    ;
                    end
                end
            7'd2 :    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[30]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd4 :
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[29]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd6 :    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[28]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd8 :
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[27]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd10:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[26]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd12:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[25]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd14:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[24]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd16:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[23]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd18:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[22]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd20:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[21]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd22:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[20]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd24:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[19]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd26:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[18]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd28:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[17]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd30:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[16]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd32:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[15]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd34:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[14]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd36:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[13]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd38:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[12]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd40:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[11]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd42:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[10]       ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd44:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[9]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd46:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[8]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd48:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[7]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd50:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[6]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd52:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[5]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd54:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[4]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd56:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[3]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd58:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[2]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd60:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[1]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd62:    
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_mosi  <=  I_data_in[0]        ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b0                ;
                end
            7'd63:
                begin
                    O_spi_cs    <=  1'b0                ;
                    O_spi_sck   <=  1'b0                ;
                    R_tx_state  <=  R_tx_state + 1'b1   ;
                    O_tx_done   <=  1'b1                ;
                end
            7'd64:    
                begin
                    O_spi_cs    <=  1'b1                ;
                    O_spi_sck   <=  1'b1                ;
                    R_tx_state  <=  1'b0                ;
                    O_tx_done   <=  1'b0                ;
                end
            default:R_tx_state  <=  7'd0                ;   
        endcase 
    end
    else begin
            R_tx_state  <=  4'd0    ;
            O_tx_done   <=  1'b0    ;
            O_spi_cs    <=  1'b1    ;
            O_spi_sck   <=  1'b0    ;
            O_spi_mosi  <=  1'b0    ;
    end      
end

endmodule

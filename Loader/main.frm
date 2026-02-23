VERSION 5.00
Begin VB.Form Mainfrm 
   Caption         =   "Mainfrm"
   ClientHeight    =   2055
   ClientLeft      =   60
   ClientTop       =   405
   ClientWidth     =   3045
   LinkTopic       =   "Form1"
   ScaleHeight     =   2055
   ScaleWidth      =   3045
   StartUpPosition =   3  'Windows Default
End
Attribute VB_Name = "Mainfrm"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Private Sub Form_Load()
    Call LaunchAndPatch
    End ' Tutup loader setelah menjalankan aplikasi
End Sub

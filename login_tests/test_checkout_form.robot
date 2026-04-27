*** Settings ***
Library         SeleniumLibrary
Test Setup      Open Browser To Checkout Page    # รัน Keyword นี้ก่อนเริ่มแต่ละ Test Case
Test Teardown   Close Browser                    # ปิดเบราว์เซอร์เมื่อจบแต่ละ Test Case

*** Variables ***
${URL}          https://www.saucedemo.com/
${BROWSER}      chrome
${USERNAME}     standard_user
${PASSWORD}     secret_sauce

*** Test Cases ***
TC01: ตรวจสอบการกรอกข้อมูลครบถ้วนและถูกต้อง
    [Documentation]    กรอกข้อมูลครบทุกช่อง ต้องสามารถผ่านไปหน้าถัดไปได้
    Input Text      id=first-name      Robot
    Input Text      id=last-name       Tester
    Input Text      id=postal-code     10110
    Click Button    id=continue
    # ตรวจสอบว่าผ่านไปหน้า Checkout Step 2 (หน้าสรุปยอด) ได้สำเร็จ
    Wait Until Element Is Visible    css=.summary_info    timeout=5s

TC02: ตรวจสอบกรณีไม่กรอกชื่อ
    [Documentation]    เว้นว่างช่อง First Name ต้องขึ้น Error
    Input Text      id=first-name      ${EMPTY}
    Input Text      id=last-name       Tester
    Input Text      id=postal-code     10110
    Click Button    id=continue
    # ตรวจสอบว่ามี Error สีแดงเด้งขึ้นมาเตือนว่าให้กรอกชื่อ
    Element Text Should Be    css=[data-test="error"]    Error: First Name is required

TC03: ตรวจสอบกรณีไม่กรอกนามสกุล
    [Documentation]    เว้นว่างช่อง Last Name ต้องขึ้น Error
    Input Text      id=first-name      Robot
    Input Text      id=last-name       ${EMPTY}
    Input Text      id=postal-code     10110
    Click Button    id=continue
    # ตรวจสอบว่ามี Error สีแดงเด้งขึ้นมาเตือนว่าให้กรอกนามสกุล
    Element Text Should Be    css=[data-test="error"]    Error: Last Name is required

TC04: ตรวจสอบการกรอก Space ในฟิลด์ข้อมูล
    [Documentation]    พิมพ์แค่เคาะ Spacebar ต้องถือว่าข้อมูลไม่ถูกต้องและขึ้น Error
    Input Text      id=first-name      ${SPACE}
    Input Text      id=last-name       ${SPACE}
    Input Text      id=postal-code     ${SPACE}
    Click Button    id=continue
    # ระบบที่ดีไม่ควรยอมรับ Space ว่างๆ เป็นชื่อคน จึงควรติด Error
    Element Text Should Be    css=[data-test="error"]    Error: First Name is required


*** Keywords ***
Open Browser To Checkout Page
    [Documentation]    สเต็ปเตรียมความพร้อม: เปิดเว็บ ล็อกอิน และตรงมาที่หน้า Checkout
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Set Selenium Speed    0.2s
    
    # 1. Login
    Wait Until Element Is Visible    id=user-name    timeout=5s
    Input Text      id=user-name    ${USERNAME}
    Input Text      id=password     ${PASSWORD}
    Click Button    id=login-button
    
    # 2. Add product to cart
    Wait Until Element Is Visible    id=add-to-cart-sauce-labs-backpack    timeout=5s
    Click Button    id=add-to-cart-sauce-labs-backpack
    
    # 3. Go to cart and checkout
    Click Link      css=.shopping_cart_link
    Wait Until Element Is Visible    id=checkout    timeout=5s
    Click Button    id=checkout
    
    # รอจนกว่าฟอร์มกรอกชื่อจะขึ้น ถือว่าพร้อมเริ่มเทสต์
    Wait Until Element Is Visible    id=first-name    timeout=5s
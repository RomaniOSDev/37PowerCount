# Widget Setup Instructions

## Как добавить виджеты в приложение

### Шаги:

1. **Откройте проект в Xcode**

2. **Добавьте Widget Extension:**
   - File → New → Target
   - Выберите "Widget Extension"
   - Назовите его "PowerCountWidget"
   - Убедитесь, что "Include Configuration Intent" НЕ отмечен (для простого статического виджета)

3. **Переместите файл виджета:**
   - Переместите `37PowerCount/Widgets/PowerCountWidget.swift` в новый Widget Extension target
   - Или скопируйте содержимое в новый файл в Widget Extension

4. **Настройте App Groups (опционально, для обмена данными):**
   - В Capabilities добавьте App Groups для основного приложения и виджета
   - Используйте один и тот же Group ID (например: `group.com.powercount.app`)

5. **Обновите DataManager для App Groups (если используете):**
   ```swift
   // Вместо UserDefaults.standard используйте:
   let sharedDefaults = UserDefaults(suiteName: "group.com.powercount.app")
   ```

6. **Соберите и запустите:**
   - Выберите схему Widget Extension
   - Запустите на симуляторе или устройстве
   - Добавьте виджет на главный экран

### Примечания:

- Виджеты обновляются автоматически системой iOS
- Максимальная частота обновления: каждые 15 минут
- Виджеты имеют ограниченный доступ к данным приложения
- Для обмена данными между приложением и виджетом используйте App Groups


